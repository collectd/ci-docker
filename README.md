Helper images for building collectd
===================================

Here is a collection of manifests used to build the Docker images hosted at:
<https://cloud.docker.com/u/collectd/repository/docker/collectd/ci/tags>

All Docker images are built from `main` using two parameterized Dockerfiles:

- `Dockerfile.debian` (used for Debian and Ubuntu targets)
- `Dockerfile.redhat` (used for CentOS and Fedora targets)

Each target has its own directory (for example `debian13/` or `fedora39/`),
paired with a shared family directory (`debian-shared/` or `redhat-shared/`):

- `<family>-shared/packages` and `<distro>/packages` list the packages to
  install (combined and deduplicated at build time).
- `<family>-shared/expected-plugins` and `<distro>/expected-plugins` list the
  plugins collectd is expected to build on that target.
- For Debian and Ubuntu targets, these files may have architecture specific
  variants, e.g. `packages.amd64`, which are only used when building
  for that architecture.

We stick to the official repositories and only install packages found there,
to ensure collectd releases integrate smoothly in these distributions.

You can build an image locally by passing `BASE_IMAGE` and `DISTRO`:

```shell
docker build -f Dockerfile.debian --build-arg BASE_IMAGE=debian:trixie --build-arg DISTRO=debian13 -t collectd/ci:debian13 .
```

GitHub Actions take care of building these images and pushing them to
`cloud.docker.com`:

- `daily-jobs.yml`: rebuilds `debian_unstable` and `fedora_main` daily.
- `weekly-jobs.yml`: rebuilds release distributions weekly.
- `merge-jobs.yml`: rebuilds and pushes all targets on push to `main`.
- `pr-jobs.yml`: builds and tests all targets on pull requests to `main`.

The `debian13` image is built for both `amd64` and `arm64`, so it runs
natively on ARM machines such as Apple Silicon Macs. The architecture specific
images are also available as `debian13-amd64` and `debian13-arm64`.

Here's an example of how you can build collectd on Debian unstable:

```shell
git clone https://github.com/collectd/collectd
docker run -it --rm -v $PWD/collectd:/collectd -w /collectd collectd/ci:debian_unstable
./build.sh && ./configure && make all check
```
