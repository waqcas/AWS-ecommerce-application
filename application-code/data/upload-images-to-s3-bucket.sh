#!/bin/bash

BUCKET_NAME=$1
REGION=$2
S3_PREFIX="images/products"



aws s3 cp ./application-code/data/product-images/ s3://$BUCKET_NAME/$S3_PREFIX --recursive
