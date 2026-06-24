#!/usr/bin/env bash
helm uninstall modern-data-science-template
kubectl delete pvc modern-data-science-template-code-modern-data-science-template-0
kubectl delete pvc modern-data-science-template-data-modern-data-science-template-0

