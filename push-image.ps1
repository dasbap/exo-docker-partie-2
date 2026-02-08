param(
  [string]$DockerHubUser = $env:DOCKERHUB_USER
)

if (-not $DockerHubUser) {
  Write-Error "Provide your Docker Hub username via -DockerHubUser or set DOCKERHUB_USER env var."
  exit 1
}

if (-not $DockerHubUser) {
  Write-Host "Building local image 'gran-projet:latest'"
  docker build -t gran-projet:latest .
  Write-Host "Built local image 'gran-projet:latest'. To push to Docker Hub, provide -DockerHubUser <user> or set DOCKERHUB_USER env var."
  exit 0
}

$imageName = "$DockerHubUser/gran-projet:p2-latest"

Write-Host "Building image and tagging as $imageName"
docker build -t gran-projet:latest .
docker tag gran-projet:latest $imageName

Write-Host "Please run 'docker login' now if not already logged in."
Write-Host "Pushing $imageName to Docker Hub..."
docker push $imageName
Write-Host "Push finished."
