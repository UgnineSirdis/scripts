import json
import subprocess
import re
import inspect


debug_log = False  # Set to True to enable debug logging
trace_log = False  # Set to True to enable trace logging


GITHUB_REPO = "ydb-platform/ydb"


def run_capture_output(args):
    result = subprocess.run(args, text=True, capture_output=True)
    if result.returncode != 0:
        raise RuntimeError(f"Command failed with error: {result.stderr.strip()}")
    return result.stdout


def run_git(args):
    run_args = ["git"]
    run_args.extend(args)
    if debug_log:
        print(f"Running git command: {' '.join(run_args)}")
    output = run_capture_output(run_args)
    if debug_log:
        print(f"Command output: {output}")
    return output


def get_git_exit_code(args):
    run_args = ["git"]
    run_args.extend(args)
    if debug_log:
        print(f"Running git command: {' '.join(run_args)}")
    result = subprocess.run(run_args, text=True)
    return result.returncode


FULL_COMMIT_HASH_LENGTH = 40


def get_full_commit_hash(commit_hash):
    if len(commit_hash) >= FULL_COMMIT_HASH_LENGTH:
        return commit_hash
    # "^{commit}" makes git fail on an ambiguous or non-commit prefix instead of returning something else
    return run_git(["rev-parse", "--verify", f"{commit_hash}^{{commit}}"]).strip()


def is_ancestor(commit_hash, branch):
    code = get_git_exit_code(["merge-base", "--is-ancestor", commit_hash, branch])
    if code == 0:
        return True
    elif code == 1:
        return False
    else:
        raise RuntimeError(f"Unexpected exit code {code} for command: {' '.join(['git'] + ['merge-base', '--is-ancestor', commit_hash, branch])}")


def get_diverge_commit(branch1, branch2, branch3=None, branch4=None):
    """
    Get the commit where two branches diverge.
    """
    args = ["merge-base", branch1, branch2]
    if branch3:
        args.append(branch3)
    if branch4:
        args.append(branch4)
    return run_git(args).strip()


BODY_SEPARATOR = "\ncommit-body:\n"


def parse_cherry_picked_from(message):
    """
    Get hashes from "(cherry picked from commit <hash>)" lines of a commit message.
    """
    return re.findall(r'\(cherry picked from commit ([0-9a-f]{7,40})\)', message)


class GitLogItem:
    def __init__(self, output):
        if debug_log:
            print(f"Parsing log item: {output}")
        newline_index = output.find("\n")
        if newline_index == -1:
            raise ValueError("Empty log item output")
        self.commit_hash = output[:newline_index]
        self.lazy_full_commit_hash = None
        title_and_body = output[newline_index + 1:]
        title, _, body = title_and_body.partition(BODY_SEPARATOR)
        self.commit_title = title.strip()
        self.cherry_picked_from = [get_full_commit_hash(h) for h in parse_cherry_picked_from(body)]
        self.commit_normalized_title = self.commit_title
        self.normalize_title()
        self.parse_prs()

        if debug_log:
            print(f"Parse result: {self.__str__()}")

    def __str__(self):
        return f"{self.commit_hash} - \"{self.commit_normalized_title}\""

    def __repr__(self):
        return self.__str__()

    def trace_remove(self, prev_title, f_name):
        changed = self.commit_normalized_title != prev_title
        if trace_log and changed:
            print(f"Normalizing title with {f_name}: \"{prev_title}\" -> \"{self.commit_normalized_title}\"")
        return changed

    def remove_prs_from_title(self):
        prev_title = self.commit_normalized_title
        title = self.commit_normalized_title.strip()
        title = re.sub(r'\s*\(#\d+\)$', '', title)
        self.commit_normalized_title = title.strip()
        return self.trace_remove(prev_title, inspect.currentframe().f_code.co_name)

    def remove_stable_branch_from_title(self):
        merge_into_regexp = r'^([mM]erge\s*((to)|(into)\s*)?)?'
        branch_name_regexp = r'(([Ss]table-)|([Ss]tream-nb-)|([Nn]ebius[-\s]))?'
        branch_number_regexp = r'\d+[-.\s]\d+([-.\s]\d+)?([-.\s](\d+)|(hotfix))?([-.\s]\d+)?'
        regexp = merge_into_regexp + r'\[?' + branch_name_regexp + branch_number_regexp + r'\]?([:.\s])?'
        return self.remove_regexp(regexp, inspect.currentframe().f_code.co_name)

    def remove_stable_branch_from_title_end(self):
        branch_name_regexp = r'(([Ss]table-)|([Ss]tream-nb-)|([Nn]ebius[-\s]))?'
        branch_number_regexp = r'\d+[-.\s]\d+([-.\s]\d+)?([-.\s](\d+)|(hotfix))?([-.\s]\d+)?'
        regexp = r'\s*\(?' + branch_name_regexp + branch_number_regexp + r'\)?\s*$'
        return self.remove_regexp(regexp, inspect.currentframe().f_code.co_name)

    def remove_ticket_from_begin(self):
        regexp = r'^\(?\[?[A-Z]+\-\d+\]?\)?:?'
        return self.remove_regexp(regexp, inspect.currentframe().f_code.co_name)

    def remove_ticket_from_end(self):
        regexp = r'\(?\[?[A-Z]+\-\d+\]?\)?\s*$'
        return self.remove_regexp(regexp, inspect.currentframe().f_code.co_name)

    def remove_github_dots_sign(self):
        prev_title = self.commit_normalized_title
        title = self.commit_normalized_title.strip()
        pos = title.find("…")
        if pos != -1:
            title = title[:pos]
            # It also coulb be part of a PR number
            while len(title) and title[len(title) - 1].isdigit():
                title = title[:-1]
            if len(title) and title[len(title) - 1] == "#":
                title = title[:-1]
            if len(title) and title[len(title) - 1] == "(":
                title = title[:-1]
        self.commit_normalized_title = title.strip()
        return self.commit_normalized_title != prev_title

    def remove_regexp(self, regexp, f_name):
        prev_title = self.commit_normalized_title
        title = self.commit_normalized_title.strip()
        title = re.sub(regexp, '', title)
        self.commit_normalized_title = title.strip()
        return self.trace_remove(prev_title, f_name)

    def remove_brackets(self):
        prev_title = self.commit_normalized_title
        title = self.commit_normalized_title.strip()
        if title.startswith("[]"):
            title = title[2:]
        if title.startswith("[ ]"):
            title = title[3:]
        self.commit_normalized_title = title.strip()
        return self.trace_remove(prev_title, inspect.currentframe().f_code.co_name)

    def remove_merge_marker(self):
        prev_title = self.commit_normalized_title
        title = self.commit_normalized_title.strip()
        merge_markers = [
            " - merge to",
            ": merge to",
            " merge to",
            " - merge",
            ": merge",
            " merge",
        ]
        for marker in merge_markers:
            if title.endswith(marker):
                title = title[:len(title) - len(marker)]
        self.commit_normalized_title = title.strip()
        return self.trace_remove(prev_title, inspect.currentframe().f_code.co_name)

    def remove_something(self):
        return self.remove_prs_from_title() or \
               self.remove_stable_branch_from_title() or \
               self.remove_stable_branch_from_title_end() or \
               self.remove_ticket_from_begin() or \
               self.remove_ticket_from_end() or \
               self.remove_github_dots_sign() or \
               self.remove_brackets() or \
               self.remove_merge_marker()

    def normalize_title(self):
        while self.remove_something():
            pass

    def parse_prs(self):
        full_title = self.commit_title
        self.prs = []
        # Find all occurrences of #<id> where <id> is one or more digits.
        # A PR number cut by "…" is incomplete, so skip it.
        matches = re.findall(r'#(\d+)(?![\d…])', full_title)
        self.prs = [int(pr_id) for pr_id in matches]

    def github_link(self):
        return f"https://github.com/{GITHUB_REPO}/commit/{self.commit_hash}"

    @property
    def full_commit_hash(self):
        if self.lazy_full_commit_hash is None:
            self.lazy_full_commit_hash = get_full_commit_hash(self.commit_hash)
        return self.lazy_full_commit_hash



def get_log(branch, from_commit=None):
    """
    Get the commit log for a branch, optionally starting from a specific commit.
    """
    args = ["log", branch, "--no-merges", "--pretty=format:commit-hash:%H%n%s%ncommit-body:%n%b"]
    if from_commit:
        args.append(f"{from_commit}..{branch}")
    output = run_git(args).strip()
    items = output.split("commit-hash:")
    result = []
    for i in items:
        if i:
            result.append(GitLogItem(i))
    return result


def get_parents(commit_hash):
    return run_git(["rev-list", "--parents", "-n", "1", commit_hash]).split()[1:]


def run_gh_api(path):
    args = ["gh", "api", f"repos/{GITHUB_REPO}/{path}"]
    if debug_log:
        print(f"Running gh command: {' '.join(args)}")
    return json.loads(run_capture_output(args))


def get_pr_info(pr_number):
    return run_gh_api(f"pulls/{pr_number}")


def get_commit_pr(commit_hash):
    """
    Get the number of the merged GitHub PR that brought the commit, or None if there is no such PR.
    """
    full_hash = get_full_commit_hash(commit_hash)
    prs = [pr for pr in run_gh_api(f"commits/{full_hash}/pulls") if pr["merged_at"]]

    # A squash or rebase merge creates the commit itself, so this PR is the commit's origin.
    # Otherwise the commit came with a merge commit and can also be a part of PRs to other branches.
    for pr in prs:
        if pr["merge_commit_sha"] == full_hash:
            return pr["number"]
    if prs:
        return min(prs, key=lambda pr: pr["merged_at"])["number"]
    return None


def is_suspicious_squash_pr(commit_hash):
    """
    Return PR number if the commit came with a PR that squashed several commits into one,
    so the original commits can't be found in the branch by their hashes or titles.
    """
    pr_number = get_commit_pr(commit_hash)
    if pr_number is None:
        return None
    pr = get_pr_info(pr_number)
    if pr["commits"] <= 1:
        return None

    # The given commit may be the first copy made by a rebase merge, and its parent is the base branch,
    # so look at the last commit the PR put into the branch instead.
    parents = get_parents(pr["merge_commit_sha"])
    if len(parents) > 1:
        return None

    # In a rebase merge the parent is the previous copy from the same PR,
    # in a squash merge it is the base branch head.
    if get_commit_pr(parents[0]) != pr_number:
        return pr_number
    else:
        return None


def get_changed_files(commit_hash):
    """
    Get the list of files changed by a commit.
    """
    output = run_git(["diff-tree", "--no-commit-id", "--name-only", "-r", "--root", commit_hash])
    return [line for line in output.split("\n") if line]


def changes_only(commit_hash, exclude_dirs, exclude_files):
    """
    Return True if all files changed by the commit are in exclude_files
    or under one of exclude_dirs, otherwise False.
    """
    files = get_changed_files(commit_hash)
    if not files:
        return False
    dirs = [d.rstrip("/") + "/" for d in exclude_dirs]
    for path in files:
        if path in exclude_files:
            continue
        if any(path.startswith(d) for d in dirs):
            continue
        return False
    return True
