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
