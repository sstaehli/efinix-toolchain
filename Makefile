REGISTRY?=gitlab-registry.airhead.ch
TAG:=2026.1

.PHONY: all
all: create_image push_image
	docker system prune

.PHONY: create_image
create_image:
	docker build \
	--file ./Dockerfile \
	--tag build/efinix-toolchain:$(TAG) \
	--no-cache .
	docker tag build/efinix-toolchain:$(TAG) build/efinix-toolchain:latest

.PHONY: push_image
push_image:
	@IMAGE_ID=$$(docker images --quiet build/efinix-toolchain:latest); \
	echo "Pushing image with image ID: $$IMAGE_ID"
	docker tag  build/efinix-toolchain:$(TAG) $(REGISTRY)/containers/toolchains/efinix-toolchain:$(TAG)
	docker tag  build/efinix-toolchain:$(TAG) $(REGISTRY)/containers/toolchains/efinix-toolchain:latest
	docker login $(REGISTRY)
	docker push $(REGISTRY)/containers/toolchains/efinix-toolchain:$(TAG)
	docker push $(REGISTRY)/containers/toolchains/efinix-toolchain:latest

.PHONY: clean
clean:
	docker rmi  build/efinix-toolchain:$(TAG)
	docker rmi  build/efinix-toolchain:latest
	docker rmi $(REGISTRY)/containers/toolchains/efinix-toolchain:$(TAG)
	docker rmi $(REGISTRY)/containers/toolchains/efinix-toolchain:latest