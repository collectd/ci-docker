Helper images for building collectd
===================================

Here is a collection of manifests used to build the Docker images hosted at:
<https://cloud.docker.com/u/collectd/repository/docker/collectd/ci/tags>

There is one branch per distribution/version (for example `debian13` or
`fedora39`) against which collectd is tested, producing the Docker image
`collectd/ci:<branch>`.

- **`main` branch:** Holds shared files and the scheduled GitHub Actions
  workflows (`.github/workflows/weekly-jobs.yml` and `daily-jobs.yml`) that
  check out and rebuild each active distro branch on a schedule. To add or
  retire a scheduled image, update the `matrix.branch` list on `main`.
- **Distribution branches:** Each distro branch contains the `Dockerfile`,
  helper scripts, and expected-plugin lists for that target. Pushing to a
  distro branch triggers `.github/workflows/merge-jobs.yml` to build and push
  `collectd/ci:<branch>`. Common changes from `main` are merged into distro
  branches when needed.

Each Dockerfile contains a list of package names (mostly support libraries) to
install, and a list of plugins collectd *main* is expected to build based on
them. We want to stick to the official repositories, and only install packages
found there, to ensure collectd releases integrate smoothly in these
distributions.

GitHub Actions take care of building these images and pushing them to
`cloud.docker.com`.

NOTE: Debian unstable ("Sid") and Fedora unstable ("Rawhide") are rebuilt daily
(as these distributions change frequently).

The goal is to have the resulting images fit in the collectd project's CI, but
they are free to use for any other case.

Here's an example of how you can build collectd on Debian unstable:

```shell
git clone https://github.com/collectd/collectd
docker run -it --rm -v $PWD/collectd:/collectd -w /collectd collectd/ci:debian_unstable
./build.sh && ./configure && make all check
```
