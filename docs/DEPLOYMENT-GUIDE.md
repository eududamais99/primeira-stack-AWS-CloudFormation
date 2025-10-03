# 📖 Guia de Implantação

## Pré-requisitos

1. Conta AWS ativa
2. AWS CLI configurado
3. Permissões adequadas

## Deploy Manual

### 1. Via AWS Console
1. Acesse CloudFormation no Console AWS
2. Clique em "Create Stack"
3. Faça upload do template
4. Configure parâmetros
5. Revise e crie

### 2. Via AWS CLI
```bash
aws cloudformation create-stack \
  --stack-name minha-stack \
  --template-body file://templates/s3-bucket-template.yaml \
  --parameters file://templates/parameters-dev.json
```

## Deploy Automatizado

Use os scripts fornecidos:
```bash
./scripts/deploy.sh all
```

## Ambientes

- **Dev:** Para desenvolvimento e testes
- **Prod:** Para produção (cuidado!)

## Monitoramento

Verificar status:
```bash
aws cloudformation describe-stacks --stack-name NOME
```
