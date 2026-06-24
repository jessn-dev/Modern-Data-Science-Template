#!/usr/bin/env bash

kubectl apply -f helm/mac-storage.yaml

helm --debug=true install modern-data-science-template helm/modern-data-science-template --values=helm/modern-data-science-template/values.yaml