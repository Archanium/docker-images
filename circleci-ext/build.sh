#!/usr/bin/env bash
# Build every image even if one fails, but let the job go red at the end.
FAILED=0
trap 'FAILED=1' ERR
# Only master publishes. The tags and build caches below are the ones CI jobs
# pull, so any other branch builds the images without pushing anything.
PUBLISH=()
if [[ "${CIRCLE_BRANCH}" = "master" ]]; then
  PUBLISH=(--push)
fi
docker buildx create --use
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.0-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.0-buildcache,mode=max} \
   --tag "archanium/dreamshop-php:8.0" "${PUBLISH[@]}" --file Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.0-browsers-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.0-browsers-buildcache,mode=max} \
   --tag "archanium/dreamshop-php:8.0-browsers" "${PUBLISH[@]}" --file browsers.Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-builder:8.0-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-builder:8.0-buildcache,mode=max} \
   --tag "archanium/dreamshop-builder:8.0" "${PUBLISH[@]}" --file builder.Dockerfile  .

docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.1-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.1-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.1 \
   --tag "archanium/dreamshop-php:8.1" "${PUBLISH[@]}" --file Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.1-browsers-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.1-browsers-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.1-browsers \
   --tag "archanium/dreamshop-php:8.1-browsers" "${PUBLISH[@]}" --file browsers.Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-builder:8.1-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-builder:8.1-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.1-browsers \
   --tag "archanium/dreamshop-builder:8.1" "${PUBLISH[@]}" --file builder.Dockerfile  .

# --- PHP 8.3 "next" CI executors ---------------------------------------------
# The dreamshop suite still runs on :8.1 (see .circleci/continue_config.yml).
# These :8.3 images exist so the opt-in "test-next-php" CI path can run the same
# suite on PHP 8.3 without changing what the default pipeline uses. Mirror of the
# 8.1 blocks above; upstream cimg/php:8.3 and cimg/php:8.3-browsers both exist.
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.3-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.3-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.3 \
   --tag "archanium/dreamshop-php:8.3" "${PUBLISH[@]}" --file Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-php:8.3-browsers-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-php:8.3-browsers-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.3-browsers \
   --tag "archanium/dreamshop-php:8.3-browsers" "${PUBLISH[@]}" --file browsers.Dockerfile  .
docker buildx build \
   --cache-from type=registry,ref=archanium/dreamshop-builder:8.3-buildcache \
   ${PUBLISH:+--cache-to type=registry,ref=archanium/dreamshop-builder:8.3-buildcache,mode=max} \
   --build-arg PHP_VERSION=8.3-browsers \
   --tag "archanium/dreamshop-builder:8.3" "${PUBLISH[@]}" --file builder.Dockerfile  .

exit "$FAILED"
