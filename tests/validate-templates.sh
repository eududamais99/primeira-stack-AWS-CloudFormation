#!/bin/bash

# Script para validar todos os templates CloudFormation

echo "🔍 Validando templates CloudFormation..."

TEMPLATES_DIR="templates"
ERROR_COUNT=0

for template in $TEMPLATES_DIR/*.yaml; do
    echo "Validando: $template"

    if aws cloudformation validate-template --template-body file://$template > /dev/null 2>&1; then
        echo "✅ $template - OK"
    else
        echo "❌ $template - ERRO"
        ERROR_COUNT=$((ERROR_COUNT + 1))
    fi
done

if [ $ERROR_COUNT -eq 0 ]; then
    echo "🎉 Todos os templates são válidos!"
    exit 0
else
    echo "💥 $ERROR_COUNT template(s) com erro!"
    exit 1
fi
