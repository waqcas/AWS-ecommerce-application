#!/bin/bash

AWS_ACCOUNT=$(aws sts get-caller-identity --query "Account" --output text)

#build user-service container
docker build -t $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/user-service:latest ./application-code/services/user-service
docker build -t $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/product-service:latest ./application-code/services/product-service
docker build -t $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/order-service:latest ./application-code/services/order-service
docker build -t $AWS_ACCOUNT.dkr.ecr.$1.amazonaws.com/ecommerce/cart-service:latest ./application-code/services/cart-service
