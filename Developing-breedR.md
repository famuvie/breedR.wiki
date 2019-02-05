## Set up the development environment


1. [Fork](https://help.github.com/articles/working-with-forks/) GitHub's breedR repo. This will be your __remote__ repository.

2. Build your __local__ development repository by [cloning](https://help.github.com/articles/cloning-a-repository/) your remote repo.

3. [Configure](https://help.github.com/articles/configuring-a-remote-for-a-fork/) my GitHub's breedR repo as your __upstream__ repository, in order to be able to merge the latest changes into your repositories

4. Install the PROGSF90 binaries within your development tree.
`check_progsf90()` will install the right version for your platform in the right
place, and will do nothing if you have them already installed. (Make sure your
working directory is breedR's source tree by opening RStudio's project, or
starting R from there, or using `setwd`).

    ``` r
    library(devtools)
    load_all()
    check_progsf90()
    ```

    Alternatively, if you already have the binaries (like in a installed version of breedR) you can simply make a soft-link from `inst/bin` in the development tree pointing to `bin` in the installed package:

    ``` r
    library(devtools)
    load_all()
    inst_bins <- file.path(
        installed.packages()["breedR", "LibPath"],
        "breedR", "bin"
    )
    file.symlink(
        inst_bins,
        breedR.getOption("breedR.bin")
    )
    ```
    


## Guidelines and workflows

### Versioning

I follow the [semantic
versioning](http://yihui.name/en/2013/06/r-package-versioning/) rules with
adaptations for R-packages from Yi Hui.


### Git branching workflow

I really like the following
[git-flow](http://nvie.com/posts/a-successful-git-branching-model/) from Vincent
Driessen to decide what to commit and where. However, I tend to like
overly-complicated things. Honestly, for breedR, I should not spend more time
thinking about how to commit new code than wrinting it.

So I finally adopted a simpler [Feature Branch
Workflow](https://www.atlassian.com/git/tutorials/comparing-workflows#feature-branch-workflow)
where the latest breedR version lives in `master` and everything else (from
hotfixes to large feature developments) takes place in a specific branch with a
meaningful name. Simple and straightforward. If it is good enough for
[Github](http://scottchacon.com/2011/08/31/github-flow.html) then it is for
breedR as well.

All right, perhaps some little documentation fixes are committed directly to
`master` from time to time, what the hell.


#### Before merging into `master`

Some _routine operations_ are necessary:

1. Make sure the __documentation__ is up to date: `devtools::document()`. Commit
any changes if necessary (preferably together with the corresponding changes in
the codebase: `get rebase -i --autosquash`)

1. Run a spell checker in all documentation: `breedR_spellcheck()` and fix
issues, or add exceptions to the list of ignored terms in the function
definition.

1. Review the [list of open issues](https://github.com/famuvie/breedR/issues),
and check that the relevant commit messages include `fix #\\d+` codes.
Alternatively, include the fix codes in the `metadata` commit

1. If `master` has evolved since `feature-branch` started, then make sure the
merge will succeed and everything will work as expected afterwards. Either
_rebase_ `feature-branch` on `master`, or _merge_ `master` into
`feature-branch`. Solve any conflicts.

1. Commit `metadata` updates:

    - Add an item to `NEWS`

    - Bump package version in `DESCRIPTION` following the _versioning_
    guidelines

1. Run all __unit tests__: `devtools::test()`

1. If changes are significant, run the __integration tests__ 
`testthat::test_dir("tests/integration")` and re-run the unit tests again (since
test data might have changed)

1. Rebuild all vignettes: `breedR.update_guides()` (package and wiki) and
commit.

1. Bundle the package into a new release dir without recompiling
vignettes to save time:

    ```
    reldir <- breedR_newrelease()
    built_path <- devtools::build(path = reldir, vignettes = FALSE)
    ```

1. Check the package locally: `devtools::check_built(built_path)`. Fix at least
all _errors_ and _warnings_, and try to figure out _notes_.

1. Push the branch and check that Travis CI builds correctly

1. Check package in R-hub windows platforms: `rhck <- rhub::check(built_path, 
platform = c("windows-x86_64-devel", "windows-x86_64-oldrel", 
"windows-x86_64-release"))`

1. Download check results and windows binaries: `download_rhub(rhck)`

1. __Merge__ into `master`, without fast-forward (`merge --no-ff`) and __push__

1. Update breedR's online repository: `breedR_release()`. This includes building
windows binaries, using _win-builder_, waiting for the e-mailed response,
manually downloading the built package and releasing the binary manually.

1. Commit and push vignette changes in the `breedR-wiki` repo


### Releasing a new version

When an important funcionality is added, or a relatively important set of fixes
and additions are gathered, we want to create a new _release_ of the package
with a short version number like `x.y`.

1. Take the current development version `x.y-z` from `master`

1. Add a version header to `NEWS` that gathers all the latest patches

1. Remove `-z` from the version number in `DESCRIPTION`

1. Commit 

1. Tag and push with something along

    ```
    git tag -a vx.y -m "Release breedR vx.y"
    git push --tags
    ```

1. Update breedR's online repo like for a regular update.


### Updating a vignette

breedR's vignettes are an important part of its documentation. They are
tutorials with examples and use cases.

The package's vignettes are synchronized with the [_Getting
Started_](https://github.com/famuvie/breedR/wiki/Getting-started) wiki page, and
they need to reproduce the behaviour of the latest available version of the
package.

A fix or update of an existing vignette usually does not require a specific
branch nor a package version update, and it is commited directly into `master`.

1. Modify vignette (src/*.Rmd)

1. Rebuild all vignettes: `breedR.update_guides()` (package and wiki)

This has the disadvantage of rebuilding all vignettes even if nothing changed
for most of them. I should make this function more flexible to allow vignette
specification, or automatically detect modified sources, or move to a Makefile
approach such as [maker](https://github.com/famuvie/maker-1) or some extension
of [rt](https://github.com/rdatsci/rt) which is probably a good idea.

1. Commit and push changes in the `breedR-wiki` repo

1. Update breedR's online repository: `breedR_release()`. This includes building
windows binaries, using _win-builder_, waiting for the e-mailed response,
manually downloading the built package and releasing the binary manually.


### Documentation

- __vignettes__: tutorials, use cases. How to combine multiple functionalities
to solve a real-life situation.

- __demos__: show specific functionality. In-depth demonstration of __one__ 
functionality using toy or real examples.

- __help reference pages/examples__: detailed documentations of function
arguments and usage. Simple examples of typical use.
