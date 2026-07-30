#!/bin/bash

# credentials are already setup


AWS_ACCOUNT=$(aws sts get-caller-identity --query "Account" --output text)

aws ecr get-login-password | docker login --username AWS --password-stdin $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com

docker push  $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/product-service:latest

docker push  $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/user-service:latest

docker push  $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/order-service:latest

docker push  $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/cart-service:latest

