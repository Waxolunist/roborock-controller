# roborock-controller

A small HTTP service that controls a Roborock vacuum: status, app routines,
stop and return to dock, plus Prometheus metrics. Built on
[python-roborock](https://github.com/Python-roborock/python-roborock).

## Development

```sh
make lint test
make image           # roborock-controller:<version>, PLATFORM=linux/arm64 by default
make push REGISTRY=registry.example.com
```

GitHub Actions runs the same checks and the image build on every pull request,
push to `main` and `v*` tag.

On a commit tagged `v1.2.3` the image is `roborock-controller:1.2.3`. Any
other commit, or a working tree with uncommitted changes, gets the commit hash
(`roborock-controller:1a2b3c4`, `1a2b3c4-dirty`), and `make push` refuses
dirty builds.

`make image` rebuilds the final stage without the layer cache, so every image
has the current Debian fixes even on an unchanged base tag. A rebuild only for
those fixes is a new patch release, so a version tag always names one image.

To release: set `version` in `pyproject.toml`, commit, tag the commit
`v<version>`, push both, then build and push the image from that tag.
