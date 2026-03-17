IMAGE_NAME := roman-api
CONTAINER_NAME := roman-api
STACK_NAME := roman-lambda

# Local Docker (Hummingbird)
build:
	finch build -t $(IMAGE_NAME) .

run:
	finch run --rm -p 8080:8080 --name $(CONTAINER_NAME) $(IMAGE_NAME)

stop:
	finch stop $(CONTAINER_NAME)

clean:
	finch rmi $(IMAGE_NAME)

# Lambda (native)
archive:
	swift package archive --disable-sandbox --allow-network-connections docker

deploy: archive
	sam deploy --stack-name $(STACK_NAME) --resolve-s3 --capabilities CAPABILITY_IAM

delete:
	sam delete --stack-name $(STACK_NAME)

.PHONY: build run stop clean archive deploy delete
