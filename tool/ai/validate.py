"""Read-only validation of repo skills and their documentation. No network."""
import json
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    print("PyYAML is required for YAML validation. Select a Python with PyYAML.")
    sys.exit(69)

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "docs/ai"
SKILLS = ROOT / ".agents/skills"
LINKS = ROOT / ".claude/skills"
BASE = """architecture feature-development state-management design-system
security-audit performance testing debugging dependency-maintenance refactoring
api-integration database accessibility ci-cd release-manager crash-monitoring
code-review documentation maintenance project-health navigation authentication
offline-sync localization platform-integration""".split()
EXTRA = ["ssh-trust", "terminal-input", "session-lifecycle"]
REQUIRED = {"flutter-" + name for name in BASE + EXTRA}
DOCUMENTS = """PROJECT_OVERVIEW TECH_STACK ARCHITECTURE PROJECT_STRUCTURE
DEVELOPMENT_WORKFLOW CODING_STANDARDS DESIGN_SYSTEM TESTING_STRATEGY
SECURITY_GUIDELINES RELEASE_PROCESS DEPENDENCY_POLICY TECHNICAL_DEBT
KNOWN_ISSUES DECISIONS SKILLS_INDEX COMMANDS PROJECT_HEALTH INITIAL_HEALTH_REPORT
SKILL_TEST_CASES SKILL_VALIDATION_REPORT USER_GUIDE_SV INSTALLATION_REPORT""".split()
SENSITIVE = re.compile(
    r"-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----|"
    r"\b(?:gh[pousr]_|github_pat_|sk-proj-|AKIA|AIza)[A-Za-z0-9_-]{16,}|"
    r"""(?i:\b(?:password|passphrase|api[_-]?key|token)\s*[:=]\s*["'][^"'\s]{6,})"""
)
errors = []


def require(condition, path, message):
    if not condition:
        errors.append(f"{path.relative_to(ROOT)}: {message}")


def read(path):
    if not path.is_file() or path.is_symlink() or ROOT not in path.resolve().parents:
        require(False, path, "missing or unsafe file")
        return ""
    content = path.read_text(encoding="utf-8")
    require(bool(content.strip()), path, "empty file")
    require(not SENSITIVE.search(content), path, "possible sensitive data, inspect locally")
    return content


def check_links(path, text):
    for url in re.findall(r"\[[^\]\n]*\]\(([^)\s]+)\)", text):
        if url.startswith(("https://", "http://", "#", "mailto:")):
            continue
        target = (path.parent / url.split("#")[0]).resolve()
        require(ROOT in target.parents and target.exists(), path, "broken or external local link")


def check_skills():
    locked = json.loads(read(ROOT / "skills-lock.json"))["skills"]
    names = {p.name for p in SKILLS.iterdir() if p.is_dir()}
    require((REQUIRED | set(locked)) <= names, SKILLS, "missing required or locked skill")
    require(names == {p.name for p in LINKS.iterdir() if not p.name.startswith(".")},
            LINKS, "link inventory differs from .agents")
    descriptions = set()
    for name in sorted(names):
        folder = SKILLS / name
        require(not folder.is_symlink(), folder, "expected canonical directory")
        link = LINKS / name
        require(link.is_symlink() and link.readlink().as_posix() == "../../.agents/skills/" + name
                and (link / "SKILL.md").is_file(), link, "expected relative directory symlink")
        path = folder / "SKILL.md"
        text = read(path)
        match = re.match(r"\A---\n(.*?)\n---\n(.+)\Z", text, re.S)
        if not match:
            require(False, path, "missing frontmatter or body")
            continue
        header, body = match.groups()
        try:
            meta = yaml.safe_load(header)
            keys = [k.value for k, _ in yaml.compose(header).value]
            if not isinstance(meta, dict) or len(keys) != len(set(keys)):
                raise ValueError()
        except (yaml.YAMLError, TypeError, ValueError, AttributeError):
            require(False, path, "invalid YAML or duplicate keys")
            continue
        require(meta.get("name") == name and len(name) <= 64
                and re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", name), path, "invalid name")
        desc = meta.get("description")
        if not isinstance(desc, str) or not 1 <= len(desc.strip()) <= 1024:
            require(False, path, "invalid description")
            continue
        require(desc.strip() not in descriptions, path, "duplicate description")
        descriptions.add(desc.strip())
        require(body.strip().startswith("#") and "[TODO:" not in body, path, "check body")
        if name not in locked:
            require(not re.search("[<>]", desc) and "## Workflow" in body
                    and "## Verification and output" in body, path, "check project skill format")
        check_links(path, body)
    print(f"{len(names)} skills, {len(locked)} locked, {len(names - set(locked))} local.")


def check_docs():
    for path in [ROOT / "AGENTS.md", *(DOCS / (name + ".md") for name in DOCUMENTS)]:
        text = read(path)
        require(text.startswith("# "), path, "missing title")
        check_links(path, text)
    index = read(DOCS / "SKILLS_INDEX.md")
    guide = read(DOCS / "USER_GUIDE_SV.md")
    cases = DOCS / "SKILL_TEST_CASES.md"
    lines = read(cases).splitlines()
    for folder in sorted(SKILLS.iterdir()):
        if not folder.is_dir():
            continue
        name = folder.name
        require(f"[{name}](" in index and name in guide, folder, "missing from index or guide")
        if name in REQUIRED:
            rows = [line for line in lines if line.startswith(f"| {name} |")]
            cells = [part.strip() for part in rows[0].strip("|").split("|")] if rows else []
            require(len(rows) == 1 and len(cells) == 5 and all(cells)
                    and len({cells[1], cells[2], cells[4]}) == 3
                    and cells[3] in REQUIRED - {name}, cases, "invalid test row for " + name)
    prompts = set(re.findall(r"^\d+\. (.+)$", guide, re.M))
    require(len(prompts) >= 50, DOCS, "fewer than 50 distinct numbered examples")
    print(f"{len(DOCUMENTS)} required documents, {len(prompts)} examples.")


if __name__ == "__main__":
    if sys.argv[1:] not in (["skills"], ["docs"]):
        print("Usage: python3 tool/ai/validate.py skills|docs")
        sys.exit(64)
    try:
        (check_skills if sys.argv[1] == "skills" else check_docs)()
    except (OSError, ValueError, KeyError, TypeError, RuntimeError):
        print("Cannot read project metadata or a link. Check permissions and file formats.")
        sys.exit(66)
    for problem in errors:
        print(problem)
    sys.exit(1 if errors else 0)
