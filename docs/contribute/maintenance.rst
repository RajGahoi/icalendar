===========
Maintenance
===========

This chapter describes the maintenance structure of icalendar.

icalendar Maintainers
---------------------

Currently the maintainers are the following people.

.. include:: ../_include/maintainers.inc

Maintainers need the following permissions.

``Admin`` access to the `repository <https://github.com/PyCalendar/icalendar>`_.
    These can be enabled by a current maintainer or a GitHub organization administrator in the `settings <https://github.com/PyCalendar/icalendar/settings/access>`_.
``Maintainer`` or ``Owner`` access to the `PyPI project <https://pypi.org/project/icalendar/>`_.
    Each owner and maintainer needs a PyPI account.
    All PyPI accounts require two-factor authentication (2FA) enabled.
    Owners can invite either new owners or maintainers in the `collaboration Section <https://pypi.org/manage/project/icalendar/collaboration/>`_ on PyPI.
    Releases publish through `Trusted Publishing <https://docs.pypi.org/trusted-publishers/>`_, which owners manage on the project's `Publishing <https://pypi.org/manage/project/icalendar/settings/publishing/>`_ page.
``Maintainer`` access to the `Read the Docs project <https://app.readthedocs.org/projects/icalendar/>`_.
    Existing maintainers can invite another maintainer through the `Maintainers <https://app.readthedocs.org/dashboard/icalendar/users/create/>`_ page.
``Environments/Configure PyPI`` access for GitHub Workflows to grant new releases from tags.
    Organization owners and repository administrators can grant this access in :menuselection:`Settings --> Environments --> PyPI`, or at https://github.com/PyCalendar/icalendar/settings/environments/674266024/edit, by adding their GitHub username to the list of :guilabel:`Required Reviewers`.
``Owner`` or ``Manager`` access to ``icalendar-coc@googlegroups.com``
    This Google Group is used for managing `Code of Conduct <https://pycal.org/code-of-conduct/>`_ infringement reports.
    ``Manager``\ s may manage and moderate messages, whereas ``Owner``\ s may also manage members.
    Management is performed through `Google Groups icalendar-coc settings <https://groups.google.com/g/icalendar-coc/settings>`_.
Maintainer in :file:`pyproject.toml`
    Maintainers should be mentioned with or without email address in the :file:`pyproject.toml` file's `maintainers' section <https://github.com/PyCalendar/icalendar/blob/7ca9db18c0847d1530520e01baf75f8ab8f4fa06/pyproject.toml#L32>`_.
Coveralls
    Create an account on `Coveralls <https://coveralls.io/github/PyCalendar/icalendar>`_.
    This will allow you to see the results of Coveralls runs over time.

    It doesn't grant you permission to configure the Coveralls GitHub app.
    That requires Owner permission in the GitHub organization PyCalendar.
    To configure the Coveralls app for icalendar, contact an `owner of the PyCalendar organization <https://github.com/orgs/PyCalendar/people?query=role%3Aowner>`_.

    .. seealso::

        `Generate test coverage report before approval of pull request <https://github.com/PyCalendar/icalendar/issues/1556>`_


Collaborators
-------------

Collaborators have write access to the repository.
As a collaborator, you can

-   merge pull requests,
-   initiate a new release, and
-   become a :ref:`code-owner`.

The maintainers of icalendar want to have as many knowledgeable people with write access taking responsibility as possible for these reasons:

-   a constant flow of fixes and new features
-   better code review
-   lower bus factor and backup
-   future maintainers

Nobody should merge their own pull requests.
If you like to review or merge pull requests of other people and you have shown that you know how to contribute, you can ask to become a collaborator.
A maintainer may ask if you would like to become one.


.. _code-owner:

Code owner
----------

A code owner is a type of collaborator or maintainer who is responsible for a specific part of the code.
Code owners are automatically requested for review when someone opens a pull request that modifies code that they own.

You may ask, or be invited, to become a code owner as part of becoming a collaborator or maintainer.
When doing so, you or the inviter may submit a pull request to update the :file:`.github/CODEOWNERS` file.

.. seealso:: `About code owners <https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners>`_

Release versions
----------------

..  seealso::
    :doc:`/reference/versions-branches`

.. _plan-releases:

Plan releases
-------------

For all releases, it's critical to communicate the release plan.

#.  Open a new issue to create and collect sub-issues, create a checklist of other tasks, and collect feedback.
#.  Create a `new milestone <https://github.com/PyCalendar/icalendar/milestones/new>`__ for the new release.
    Add issues and pull requests to the milestone.
#.  Draft a release announcement.
#.  For major releases only, ensure that every ``*.breaking`` news fragment has an entry in the :doc:`../how-to/upgrade`.


.. _new-releases:

New releases
------------

This section explains how to create a new release on `PyPI <https://pypi.org/project/icalendar/>`_.
It includes both final releases—major, minor, and patch—and pre-releases, and follows :pep:`440`.

The examples were used for the 8.0.0 release of icalendar, a major release.
Adjust the examples for the current release as needed.

Since collaborators and maintainers have write access to the repository, they can start the release process.
However, only people with ``Environments/Configure PyPI`` access can approve an automated release to PyPI.

#.  Install :ref:`prerequisites <development-prerequisites>`.

    ..  note::

        The :program:`Make` commands in this guide install dependencies and the build environment as specified in the file :file:`pyproject.toml`.

#.  Update the Windows to Olson mapping in the :mod:`~icalendar.timezone.windows_to_olson` module.

    ..  code-block:: shell

        make wo

    If there are any changes to the module, then open a pull request and merge it.

#.  Determine the new version of icalendar.

    .. code-block:: shell

        make new-version

    .. note::

        :program:`make new-version` reads the version from the ``main`` branch.
        For a backport release on a ``*.x`` branch, set ``VERSION`` manually instead.

#.  Copy and paste the new version into an environment variable to use in subsequent commands during the release process.

    .. code-block:: shell

        export VERSION=8.0.0

#.  Update the ``main`` branch.

    .. code-block:: shell

        git checkout main
        git pull

#.  If you'll create a new *major* release, update both :file:`.github/workflows/tests.yml` and :file:`.github/workflows/documentation.yml` to include the new release branch in the list of branches that trigger the CI checks.

    ..  code-block:: yaml
        :emphasize-lines: 4

        push:
          branches:
            - main
            - 8.x
          tags:
            - v*

    .. _hide-version-warning-banner:

#.  Hide the version warning banner on the "stable" version on Read the Docs.
    Update the Sphinx configuration file :file:`docs/conf.py`, which you'll commit and tag.
    Then Read the Docs will recognize the highest version tag as the "stable" version.

    ..  note::

        Toward the end of this process, you'll revert this setting on ``main``, so that the "latest" version on Read the Docs continues to display the version warning banner.

    .. code-block:: python

        html_theme_options = {
            # ...
            "show_version_warning_banner": False,

#.  Automatically replace ``0.0.0`` with the version in all files that generate documentation in :file:`src` and :file:`docs`, and update the change log :file:`CHANGES.rst` with the change log entries in :file:`/news` using `towncrier <https://pypi.org/project/towncrier/>`__.

    ..  code-block:: shell

        make changes

#.  Add the changes, create a commit on the ``main`` branch, and push the changes to prepare a release of this version.

    .. code-block:: shell

        git add CHANGES.rst docs/ news/ src/
        git add .github/workflows/tests.yml  # Only for a new major release
        git add .github/workflows/documentation.yml  # Only for a new major release
        git commit -m "version $VERSION"
        git push  # to PyCalendar/icalendar

#.  Confirm the CI checks are running on the commit and pass before continuing by visiting the repository tab `Actions <https://github.com/PyCalendar/icalendar/actions>`_.
    No tag should be pushed until CI is green on the version commit.
    If CI is not running, no release can be issued.

#.  Create a tag for the release on its release branch, push, and make sure the CI checks are running.

    a.  First, make sure you're on the ``main`` branch and it's current, in case someone else updated ``main`` while tests ran.

        .. code-block:: shell

            git checkout main
            git pull

    #.  Next, depending on the release type, do one of the following.

        ..  tab-set::

            ..  tab-item:: major release
                :sync: major

                For a major release, create a new branch, and check it out.

                .. code-block:: shell

                    git switch -c 8.x

            ..  tab-item:: minor release
                :sync: minor

                For a minor or patch release, check out the existing branch, and update it.

                .. code-block:: shell

                    git checkout 8.x
                    git pull

            ..  tab-item:: patch release
                :sync: patch

                For a minor or patch release, check out the existing branch, and update it.

                .. code-block:: shell

                    git checkout 8.x
                    git pull

            ..  tab-item:: pre-release
                :sync: pre

                For a pre-release, continue to the next step.

    #.  Next, for a final release, merge ``main`` into the release branch.
        For a pre-release, skip to the next step.

        .. code-block:: shell

            git merge main

    #.  Next, push changes upstream, changing the command according to the release type.

        ..  tab-set::

            ..  tab-item:: major release
                :sync: major

                For a major release, push, create, and track the upstream branch.

                .. code-block:: shell

                    git push -u upstream 8.x  # to PyCalendar/icalendar

            ..  tab-item:: minor release
                :sync: minor

                For a minor, patch, or pre-release, just push.

                .. code-block:: shell

                    git push  # to PyCalendar/icalendar

            ..  tab-item:: patch release
                :sync: patch

                For a minor, patch, or pre-release, just push.

                .. code-block:: shell

                    git push  # to PyCalendar/icalendar

            ..  tab-item:: pre-release
                :sync: pre

                For a minor, patch, or pre-release, just push.

                .. code-block:: shell

                    git push  # to PyCalendar/icalendar

    #.  Next, create a tag, and push the tag.

        .. warning::

            Once a tag is pushed to the repository, it must not be re-tagged or deleted.
            This creates issues for downstream repositories.
            See :issue:`1033`.

        .. code-block:: shell

            git tag "v$VERSION"
            git push upstream "v$VERSION" # to PyCalendar/icalendar

#.  In the CI checks under the repository tab `Actions`_, the ``deploy-tag-to-pypi`` and ``deploy-github-release`` jobs will wait for a manual approval.
    Maintainers listed as Required Reviewers in :menuselection:`Settings --> Environments --> PyPI` will receive an email:

    .. code-block:: text

        Subject: Deployment review in PyCalendar/icalendar

        tests: PyPI is waiting for your review

    Approve the deployment under `Actions`_.
    The approval window is 30 days.
    If it expires, push a new tag with a bumped version number.

    ..  admonition:: pre-releases only

        After you create the GitHub release, on its Release page, under :guilabel:`Release label`, select the radio button :guilabel:`This is a pre-release`.
        The workflow sets it automatically for PEP 440 pre-release version tags.
        If the radio button is not selected, edit the release on GitHub and set it manually before the release is widely announced.

#.  Update the version switcher file :file:`docs/_static/version-switcher.json`.

    .. note::

        This file is configured in :file:`docs/conf.py` on *all* branches to use the version on the ``main`` branch, which is "latest" on Read the Docs.

        ..  code-block:: python

            json_url = "https://icalendar.readthedocs.io/en/latest/_static/version-switcher.json"

    The following examples were used for the 8.0.0 release.

    a.  Check out the ``main`` branch and update it.

        ..  code-block:: shell

            git checkout main
            git pull

    #.  When cutting a new *major* release version, update :file:`docs/_static/version-switcher.json` to match that version.

        -   Duplicate the second previous major version stanza and renumber it to the first previous version.
            In other words, duplicate the ``5.x`` stanza, and renumber the copy to ``6.x``.

            .. code-block:: json

                {
                    "version": "6.x",
                    "url": "https://icalendar.readthedocs.io/en/6.x/"
                },

        -   Next, edit the array item for the previous version to reflect the current major release.

            .. vale off

            .. code-block:: json
                :emphasize-lines: 2-3

                {
                    "name": "8.x (stable)",
                    "version": "v8.0.0",
                    "url": "https://icalendar.readthedocs.io/en/stable/",
                    "preferred": "true"
                },

            .. vale on

    #.  When cutting a *minor* or *patch* release version, update :file:`docs/_static/version-switcher.json` to match that version's tag name.

        .. vale off

        .. code-block:: json
            :emphasize-lines: 2-3

            {
                "name": "8.x (stable)",
                "version": "v8.0.1",
                "url": "https://icalendar.readthedocs.io/en/stable/",
                "preferred": "true"
            },

        .. vale on

    #.  For all releases, add, commit, and push the changes.

        .. code-block:: shell

            git add docs/_static/version-switcher.json
            git commit -m "Update version switcher for $VERSION"
            git push  # to PyCalendar/icalendar

#.  Revert the change in the :ref:`earlier step <hide-version-warning-banner>` by updating the Sphinx configuration file :file:`docs/conf.py` to show the version warning banner on the ``main`` branch, which is "latest" on Read the Docs.

    ..  code-block:: shell

        git checkout main
        git pull

    ..  code-block:: python

        html_theme_options = {
            # ...
            "show_version_warning_banner": True,

    ..  code-block:: shell

        git add docs/conf.py
        git commit -m "Restore version warning banner for 'latest' on Read the Docs"
        git push  # to PyCalendar/icalendar

#.  If you cut a new *major* release version, update the Sphinx configuration file :file:`docs/conf.py` on the *previous* numbered major release branch to show the version warning banner.
    For example, when releasing 8.0.0, check out ``7.x``, and update it as shown.

    .. code-block:: shell

        git checkout 6.x
        git pull

    .. code-block:: python

        html_theme_options = {
            # ...
            "show_version_warning_banner": True,

    ..  code-block:: shell

        git add docs/conf.py
        git commit -m "Show version warning banner for previous major version 6.x on Read the Docs"
        git push  # to PyCalendar/icalendar

#.  Manually trigger the "latest" version on `Read the Docs <https://app.readthedocs.org/projects/icalendar/>`_.
    To the right in the row for "latest," click the ellipsis :guilabel:`…`, and from the pop-up menu select :guilabel:`Rebuild version`.

#.  Advance the ``*.x`` stable branch to the new tag so it stays current for future backports.

    .. note::

        If the stable branch is behind the latest tag, set it to the tag before starting any backport.
        For example, if ``8.x`` is at ``v8.0.0`` but ``v8.0.1`` has been released, reset it.

        ..  code-block:: shell

            git checkout 8.x && git reset --hard v8.0.1

    .. code-block:: shell

        git checkout 8.x
        git pull
        git merge main
        git push  # to PyCalendar/icalendar

#.  Add a comment to each of the issues mentioned in the new release.

    ..  tab-set::


        ..  tab-item:: major release
            :sync: major

            ..  code-block:: text

                This is included in v8.0.0.

        ..  tab-item:: minor release
            :sync: minor

            ..  code-block:: text

                This is included in v8.0.0.

        ..  tab-item:: patch release
            :sync: patch

            ..  code-block:: text

                This is included in v8.0.0.

        ..  tab-item:: pre-release
            :sync: pre

            ..  code-block:: text

                This is included in v8.0.0a1 (alpha).

#.  Publish the release announcement.


.. _backport-releases:

Backport releases
-----------------

A backport release cherry-picks specific commits onto a ``*.x`` stable branch to ship a fix without taking everything on ``main``.

#.  Set the version:

    .. code-block:: shell

        export VERSION=7.3.3

#.  Check that the stable branch is at the latest published tag.
    If it's behind, advance it first (see the last step of :ref:`new-releases`).

    .. code-block:: shell

        git checkout 8.x
        git pull

#.  Cherry-pick the commits from ``main``:

    .. code-block:: shell

        git cherry-pick <commit-hash> [<commit-hash> ...]

    Conflicts between branches are common, usually around error types or control-flow that diverged.
    After resolving any conflicts, run ``pytest`` to confirm that tests pass.

#.  Add a news fragment in :file:`news/`.

#.  Automatically replace ``0.0.0`` with the version in all files that generate documentation in :file:`src` and :file:`docs`, and update the change log :file:`CHANGES.rst` with the change log entries in :file:`/news` using `towncrier <https://pypi.org/project/towncrier/>`__.

    ..  code-block:: shell

        make changes

#.  Commit and push to the stable branch:

    .. code-block:: shell

        git add CHANGES.rst docs/ news/ src/
        git commit -m "version $VERSION"
        git push  # to PyCalendar/icalendar

#.  Confirm CI passes, then tag:

    .. code-block:: shell

        git tag "v$VERSION"
        git push upstream "v$VERSION"

    .. warning::

        Tags can't be moved or deleted once pushed.
        If a release turns out to be broken, cut a new version.
        Don't attempt to retag.
        See :issue:`1033`.

#.  Approve the ``deploy-tag-to-pypi`` and ``deploy-github-release`` jobs in `GitHub Actions <https://github.com/PyCalendar/icalendar/actions>`_ when they appear.
    Only maintainers listed as Required Reviewers in :menuselection:`Settings --> Environments --> PyPI` can approve.
    The approval window is 30 days.
    After that, you'd need to retag the commit with a new version.

#.  Comment on each fixed issue:

    .. code-block:: text

        This is fixed in v7.3.3.

#.  Publish the release announcement.


.. _security-releases:

Security releases
-----------------

A security release follows the :ref:`backport-releases` process, with an embargo until the fix ships.

#.  Don't discuss the vulnerability publicly until the fix is released.
    If someone files a public issue, ask them to use `GitHub's private vulnerability reporting <https://github.com/PyCalendar/icalendar/security/advisories/new>`_ instead, and close the public issue.

#.  Open a draft `GitHub Security Advisory <https://github.com/PyCalendar/icalendar/security/advisories>`_.
    Request a CVE from the advisory form.
    The advisory stays private until you publish it.

#.  Develop the fix in the GHSA's private fork, or in a local branch not pushed until release day.

#.  Coordinate with the other maintainers on timing before tagging.

#.  Release the fix as a backport patch and as the next ``main`` release simultaneously.

#.  After PyPI confirms the release, publish the GHSA.

#.  Publish the release announcement.


Links
-----

This section contains useful links for maintainers and collaborators.

-   To remove private information from an iCalendar file for bug reports, use `icalendar-anonymizer <https://github.com/PyCalendar/icalendar-anonymizer>`_ either through its `website <https://icalendar-anonymizer.com/>`_ or `install it locally <https://docs.icalendar-anonymizer.com/latest/how-to/install.html>`_.
-   `Python Calendaring Ecosystem <https://pycal.org/>`_
-   `Future of icalendar, looking for maintainer #360 <https://github.com/PyCalendar/icalendar/discussions/360>`_
-   `Comment on the Plone tests running with icalendar <https://github.com/PyCalendar/icalendar/pull/447#issuecomment-1277643634>`_


Updating Python versions
------------------------

When adding support for a new Python version, or removing support for an old one, update the following files.
When searching for Python versions, use both the dotted and undotted forms, such as ``3.14`` and ``314``.
Update this list as needed.

:file:`.github/workflows/documentation.yml`
    Bump ``python-version`` keys.
:file:`.github/workflows/generate_matrix.py`
    Bump ``PYTHON_MINOR_VERSION_MIN`` and ``PYTHON_MINOR_VERSION_MAX`` variables, and ``python_version`` key.
:file:`.github/workflows/ruff.yml`
    Bump ``python-version`` key.
:file:`.github/workflows/test_generate_matrix.py`
    Bump ``CASES_ALL`` and ``CASES_MIN`` variables.
:file:`.github/workflows/tests.yml`
    Bump ``name`` of Python version and ``python-version`` keys.
:file:`docs/contribute/development.rst`
    Bump Python version ``3.xx`` in narrative text and code blocks.
:file:`docs/contribute/maintenance.rst`
    Bump Python versions for compatibility.
:file:`docs/reference/versions-branches.rst`
    Update the compatibility information.
:file:`Makefile`
    Bump ``PYTHON_VERSION_MAX`` variable.
:file:`tox.ini`
    Update ``envlist`` for supported Python versions.
    Set ``basepython`` for the minimum Python version.
:file:`pyproject.toml`
    Update ``requires-python`` key, ``classifiers`` list, and ``target-version`` under the ``tool.ruff`` table.
    ``target-version`` must be the oldest supported version of Python.
Rulesets
    Jump to the ``main`` branch's `protection rules <https://github.com/PyCalendar/icalendar/settings/rules/21082635>`_, or navigate to :menuselection:`Settings --> Rulesets --> branch: require status checks: main`.
    Under :guilabel:`Automated verification`, :guilabel:`Require status`, update the :guilabel:`Required status checks` so that they match the required test names.
Tests
    Write tests that completely cover the changes.
Code
    Search for instances of :code:`sys.version_info` where there may be conditional imports.
