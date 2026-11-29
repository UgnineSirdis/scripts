#! /usr/bin/env python3
# -*- coding: utf-8 -*-

import helpers


main_branch = "main"

# Existing Nebius branch to which we have ported changes
nebius_branch = "stream-nb-25-2"

# Stable branch/tag from which we want to make a new Nebius branch
upstream_stable_branch = "25.3.1.27"

min_title_length = 15


def print_commits(branch_name, commits):
    print(f"\n\nBranch {branch_name}:")
    for commit in commits:
        print(f"{commit.full_commit_hash} - \"{commit.commit_title}\" (~\"{commit.commit_normalized_title}\")")


def test_commit_parsing_case(src_str, hash, title, normalized_title):
    commit = helpers.GitLogItem(src_str)
    assert commit.commit_hash == hash, f"Expected hash: {hash}, got: {commit.commit_hash}"
    assert commit.commit_title == title, f"Expected title: {title}, got: {commit.commit_title}"
    assert commit.commit_normalized_title == normalized_title, f"Expected normalized title: {normalized_title}, got: {commit.commit_normalized_title}"


def test_commit_parsing():
    test_commit_parsing_case(
        "1ba20dfbc\nFix ydb read rows timeout after ds tablets restart (#17925) (#17947)",
        "1ba20dfbc",
        "Fix ydb read rows timeout after ds tablets restart (#17925) (#17947)",
        "Fix ydb read rows timeout after ds tablets restart")
    test_commit_parsing_case(
        "e87f5105b2c8e26d7ec073a9aee4e61be66214b5\nworkaround for uptime sorting with nbs/nfs nodes - merge stream-nb-25-1 (#51909)",
        "e87f5105b2c8e26d7ec073a9aee4e61be66214b5",
        "workaround for uptime sorting with nbs/nfs nodes - merge stream-nb-25-1 (#51909)",
        "workaround for uptime sorting with nbs/nfs nodes"
    )


def test_truncated_title_search():
    full = helpers.GitLogItem("1ba20dfbc\nEXT-1696: move compaction log with some statistic to debug level (#28844)")
    cut = helpers.GitLogItem("0c9cb3315\nEXT-1696: move compaction log with some stat… (#29020)")
    other = helpers.GitLogItem("420539201\nSomething else (#1)")
    assert cut.prs == [29020], cut.prs
    assert CommitsSet([other, full]).find_commit(cut) is full
    assert CommitsSet([other]).find_commit(cut) is None


class CommitsSet:
    def __init__(self, commits):
        self.commits = commits
        self.by_title = {}
        self.by_pr = {}
        self.by_hash = {}
        for commit in commits:
            self.by_hash[commit.full_commit_hash] = commit
            if len(commit.commit_normalized_title) >= min_title_length:
                self.by_title[commit.commit_normalized_title] = commit
            for pr in commit.prs:
                self.by_pr[pr] = commit

    def find_commit(self, commit):
        """
        Search for the commit by many hints, from the most to the least reliable.
        """
        # Same commit
        found = self.by_hash.get(commit.full_commit_hash)
        if found:
            return found

        # The commit was cherry-picked from a commit of this set
        for source_hash in commit.cherry_picked_from:
            found = self.by_hash.get(source_hash)
            if found:
                return found

        if len(commit.commit_normalized_title) >= min_title_length:
            found = self.by_title.get(commit.commit_normalized_title)
            if found:
                return found

        # GitHub cuts too long titles with "…": look for a full title starting with the part before it
        dots_pos = commit.commit_title.find("…")
        if dots_pos != -1:
            prefix = commit.commit_title[:dots_pos]
            for other in self.commits:
                if other.commit_title.startswith(prefix):
                    return other

        for pr in commit.prs:
            found = self.by_pr.get(pr)
            if found:
                return found
        return None


def is_one_of_branches_ancestor(commit_hash, branches):
    """
    Check if the commit is an ancestor of any of the given branches.
    """
    for branch in branches:
        if helpers.is_ancestor(commit_hash, branch):
            return True
    return False


def main():
    test_commit_parsing()
    test_truncated_title_search()

    upstream_stable_branches = [
        upstream_stable_branch,
        # "remotes/upstream/stable-24-3",
        # "remotes/upstream/stable-24-3-10-analytics",
        # "remotes/upstream/stable-24-3-10-hotfix",
        # "remotes/upstream/stable-24-3-11-hotfix",
        # "remotes/upstream/stable-24-3-13-enterprise",
        # "remotes/upstream/stable-24-3-13-hotfix",
        # "remotes/upstream/stable-24-3-13-hotfix-yasubd",
        # "remotes/upstream/stable-24-3-14-cs",
        # "remotes/upstream/stable-24-3-15-hotfix",
        # "remotes/upstream/stable-24-3-6-logbroker",
        # "remotes/upstream/stable-24-3-7-hotfix",
        # "remotes/upstream/stable-24-3-8-analytics",
        # "remotes/upstream/stable-24-3-8-analytics-misha",
        # "remotes/upstream/stable-24-3-9-cs",
        # "remotes/upstream/stable-24-3-9-hotfix",
        # "remotes/upstream/stable-24-3-enterprise",
        # "remotes/upstream/stable-24-4",
        # "remotes/upstream/stable-24-4-1-hotfix",
        # "remotes/upstream/stable-24-4-2-hotfix",
        # "remotes/upstream/stable-24-4-2-hotfix-backport/1",
        # "remotes/upstream/stable-24-4-3-hotfix",
        # "remotes/upstream/stable-24-4-4-hotfix",
        # "remotes/upstream/stable-24-4-analytics",
        # "remotes/upstream/stable-24-4-compatibility-patch",
        # "remotes/upstream/stable-24-4-enterprise",
        # "remotes/upstream/stable-24-4-version-definition",
        # "remotes/upstream/stable-25-1",
        # "remotes/upstream/stable-25-1-1",
        # "remotes/upstream/stable-25-1-1-13-hotfix",
        # "remotes/upstream/stable-25-1-1-17-hotfix",
        # "remotes/upstream/stable-25-1-1-18-hotfix",
        # "remotes/upstream/stable-25-1-1-19",
        # "remotes/upstream/stable-25-1-1-19-hotfix",
        # "remotes/upstream/stable-25-1-1-9-hotfix",
        # "remotes/upstream/stable-25-1-2",
        # "remotes/upstream/stable-25-1-2-4-hotfix",
        # "remotes/upstream/stable-25-1-2-7-rc",
        # "remotes/upstream/stable-25-1-3",
        # "remotes/upstream/stable-25-1-4",
        # "remotes/upstream/stable-25-1-4-17-hotfix",
        # "remotes/upstream/stable-25-1-4-7-hotfix",
        # "remotes/upstream/stable-25-1-analytics",
        # "remotes/upstream/stable-25-3",
        # "remotes/upstream/stable-25-3-1",
        "25.2.1.26",
        "25.1.4.18",
    ]

    exclude_files = [
        "CHANGELOG.md",
    ]

    exclude_dirs = [
        "ydb/docs",
        ".github",
    ]

    dont_merge_exceptions = {
        "30604fb9465810000643673f54ad890c919ffb94",
        "72fdd1483ff8c2c08b28d5589e9eeb0a42e9a247",
        "53ce17f7ad4a139621cc172f38238562c37eacb4",
        "f510f6f3e859e70228abbe046b1e2d907562745a",
        "601c23f2db34407f3f5f54abcf7597575c5d3cf4",
        "68d3b5a645c2e39fae74eb380aad79da53fa9ae6",
        "e4bed748090b71e23e62a7a2b16c74a7bf876cc6",
        "a1756119a9a6ee5d2eaaef80e044a9f97ddf41f0",
        "583c4fbf0d5ed32d004b401b6fef260228fbb91f",
        "bbf6fb4c2c60296de89d8c1e4c70a6e684b668c8",
    }

    diverge_commit = helpers.get_diverge_commit(upstream_stable_branch, nebius_branch)
    print(f"Diverge commit between {nebius_branch} and {upstream_stable_branch}: {diverge_commit}")

    diverge_main_commit = helpers.get_diverge_commit(main_branch, nebius_branch)
    print(f"Diverge commit between {nebius_branch} and {main_branch}: {diverge_main_commit}")

    commits_nebius = helpers.get_log(nebius_branch, diverge_commit)
    print_commits(nebius_branch, commits_nebius)

    commits_stable = helpers.get_log(upstream_stable_branch, diverge_commit)
    print_commits(upstream_stable_branch, commits_stable)

    commits_main = helpers.get_log(main_branch, diverge_main_commit)
    print_commits(main_branch, commits_main)

    upstream_commits_set = CommitsSet(commits_stable)
    main_commits_set = CommitsSet(commits_main)

    commits_to_merge = []

    for commit in commits_nebius:
        upstream_commit = upstream_commits_set.find_commit(commit)
        if upstream_commit is None:
            if commit.commit_hash in dont_merge_exceptions:
                print(f"Skipping commit {commit.commit_hash} - {commit.commit_title} due to exception")
                continue
            if is_one_of_branches_ancestor(commit.commit_hash, upstream_stable_branches):
                continue
            if helpers.changes_only(commit.commit_hash, exclude_dirs, exclude_files):
                print(f"Skipping commit {commit.commit_hash} - {commit.commit_title}: changes only excluded files/dirs")
                continue

            print(f"Found absent commit in {upstream_stable_branch}: {commit.commit_hash} - {commit.commit_title}")
            commits_to_merge.append(commit)

            main_commit = main_commits_set.find_commit(commit)
            if main_commit is None:
                print(f"Commit is absent even in main branch")
        else:
            if upstream_commit.commit_hash != commit.commit_hash:
                print(f"Equal commits:\n\tNebius: {commit.commit_hash} - {commit.commit_title}\n\tUpstream: {upstream_commit.commit_hash}: {upstream_commit.commit_title}")

    commits_to_merge.reverse()

    # Log cherry-pick runs
    cherry_pick_command_start = "git cherry-pick -X ignore-space-at-eol -x"
    cherry_pick_command = cherry_pick_command_start
    max_commits_per_one_run = 5
    commits_count_in_command = max_commits_per_one_run
    step = 1
    commits_description = ''
    advised_to_pick = set()
    print(f"\nCherry-pick commands:")
    for commit in commits_to_merge:
        if commits_count_in_command == 0:
            print(f"\n{step}. {cherry_pick_command}")
            print(commits_description)
            cherry_pick_command = cherry_pick_command_start
            commits_description = ''
            commits_count_in_command = max_commits_per_one_run
            step += 1

        main_commit = main_commits_set.find_commit(commit)
        if main_commit:
            commit_to_pick = main_commit
        else:
            commit_to_pick = commit

        skip = False
        if commit_to_pick.full_commit_hash in advised_to_pick:
            skip = True
        advised_to_pick.add(commit_to_pick.full_commit_hash)

        if not skip:
            commits_count_in_command -= 1
            cherry_pick_command += f" {commit_to_pick.full_commit_hash}"

        commits_description += f"\n- Branch commit: {commit.commit_title} - {commit.github_link()}"
        if len(commit.cherry_picked_from) > 0:
            commits_description += f"\nCherry-picked from: [" + ", ".join(commit.cherry_picked_from) + "]"
        if main_commit:
            commits_description += f"\nMain commit: {main_commit.commit_title} - {main_commit.github_link()}"
        else:
            commits_description += f"\nMain commit: not found"
        if skip:
            commits_description += f"\n// Skipped commit {commit_to_pick.full_commit_hash} (already picked above)"
        squash_pr = helpers.is_suspicious_squash_pr(commit.full_commit_hash)
        if squash_pr:
            commits_description += f"\n// Suspicious squash PR found: https://github.com/ydb-platform/ydb/pull/{squash_pr}"
    if commits_description:
        print(f"\n{step}. {cherry_pick_command}")
        print(commits_description)
    print(f"\n\nThere are {len(advised_to_pick)} commits to merge totally")

if __name__ == "__main__":
    main()
