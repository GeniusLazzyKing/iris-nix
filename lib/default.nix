{ lib }:
{
  relativeToRoot = path: lib.path.append ../. path;
}
