.PHONY: build build-arm64 push run stop clean logs help

IMAGE_NAME ?= ruiny/frpc
FRP_VERSION ?= 0.59.0
TAG ?= latest

help:
	@echo "Available targets:"
	@echo "  build        - Build Docker image for amd64"
	@echo "  build-arm64  - Build Docker image for arm64"
	@echo "  push         - Push image to registry"
	@echo "  run          - Run container with docker-compose"
	@echo "  stop         - Stop and remove container"
	@echo "  clean        - Remove image"
	@echo "  logs         - Show container logs"
	@echo ""
	@echo "Variables:"
	@echo "  IMAGE_NAME   - Docker image name (default: ruiny/frpc)"
	@echo "  FRP_VERSION  - FRP version to build (default: 0.59.0)"
	@echo "  TAG          - Image tag (default: latest)"

build:
	docker build \
		--build-arg FRP_VERSION=$(FRP_VERSION) \
		--build-arg TARGETARCH=amd64 \
		-t $(IMAGE_NAME):$(TAG) \
		-t $(IMAGE_NAME):$(FRP_VERSION) \
		.

build-arm64:
	docker build \
		--build-arg FRP_VERSION=$(FRP_VERSION) \
		--build-arg TARGETARCH=arm64 \
		-t $(IMAGE_NAME):$(TAG)-arm64 \
		-t $(IMAGE_NAME):$(FRP_VERSION)-arm64 \
		.

push:
	docker push $(IMAGE_NAME):$(TAG)
	docker push $(IMAGE_NAME):$(FRP_VERSION)

run:
	docker compose up -d

stop:
	docker compose down

clean:
	docker rmi $(IMAGE_NAME):$(TAG) || true
	docker rmi $(IMAGE_NAME):$(FRP_VERSION) || true

logs:
	docker compose logs -f
