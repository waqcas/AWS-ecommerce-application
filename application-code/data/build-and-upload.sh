#!/bin/bash

cd ./application-code/frontend/react-app || exit 1
npm install
npm run build

aws s3 sync build/ s3://waqcas-ecommerce-bucket --delete --exclude "images/*"