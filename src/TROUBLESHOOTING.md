# 🔧 Guia de Troubleshooting - CloudFormation

## Problemas Comuns e Soluções

### 1. 🚨 Erro: "Stack creation failed"

#### Sintomas:
- Stack fica em estado `CREATE_FAILED`
- Recursos não são criados corretamente

#### Possíveis Causas e Soluções:

**a) Nome do bucket S3 já existe**
```
Error: BucketAlreadyExists
```
**Solução:** Altere o nome do bucket para algo único:
```yaml
Parameters:
  BucketName:
    Default: meu-bucket-cloudformation-dio-12345
```

**b) Key pair não existe**
```
Error: InvalidKeyPair.NotFound
```
**Solução:** Criar um key pair primeiro:
```bash
aws ec2 create-key-pair --key-name minha-chave --query 'KeyMaterial' --output text > minha-chave.pem
```

**c) Limite de recursos excedido**
```
Error: LimitExceeded
```
**Solução:** Verificar limites da conta AWS e solicitar aumento se necessário.

### 2. 🔐 Erro: "Access Denied"

#### Sintomas:
- `AccessDenied` durante criação de recursos
- Permissões insuficientes

#### Soluções:

**Verificar permissões IAM:**
```bash
aws sts get-caller-identity
aws iam list-attached-user-policies --user-name SEU_USUARIO
```

**Política mínima necessária:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "cloudformation:*",
        "s3:*",
        "ec2:*",
        "iam:PassRole",
        "logs:*"
      ],
      "Resource": "*"
    }
  ]
}
```

### 3. 🌐 Problema: "Security Group inbound rules"

#### Sintomas:
- Não consegue conectar via SSH
- Servidor web não acessível

#### Diagnóstico:
```bash
# Verificar security group
aws ec2 describe-security-groups --group-ids sg-xxxxxxxxx
```

#### Solução:
Ajustar regras do Security Group no template:
```yaml
SecurityGroupIngress:
  - IpProtocol: tcp
    FromPort: 22
    ToPort: 22
    CidrIp: SEU.IP.AQUI.0/32  # Especificar seu IP real
```

### 4. 📊 Problema: "Template validation failed"

#### Sintomas:
- Erro antes mesmo de criar a stack
- Sintaxe YAML incorreta

#### Ferramentas de Validação:
```bash
# Validar template
aws cloudformation validate-template --template-body file://template.yaml

# Usar cfn-lint (recomendado)
pip install cfn-lint
cfn-lint template.yaml
```

#### Erros Comuns de YAML:
```yaml
# ❌ Errado - indentação inconsistente
Resources:
MyS3Bucket:
  Type: AWS::S3::Bucket

# ✅ Correto - indentação consistente
Resources:
  MyS3Bucket:
    Type: AWS::S3::Bucket
```

### 5. 💸 Problema: "Custos inesperados"

#### Monitoramento:
```bash
# Verificar recursos criados
aws cloudformation list-stack-resources --stack-name NOME_DA_STACK

# Verificar custos
aws ce get-cost-and-usage --time-period Start=2024-01-01,End=2024-01-31 --granularity MONTHLY --metrics BlendedCost
```

#### Prevenção:
- Usar apenas instâncias `t2.micro` (free tier)
- Configurar CloudWatch Billing Alarms
- Deletar stacks de teste regularmente

### 6. 🗑️ Problema: "Stack deletion failed"

#### Sintomas:
- Stack fica em `DELETE_FAILED`
- Alguns recursos não são removidos

#### Causas Comuns:
**a) Bucket S3 não vazio**
```bash
# Esvaziar bucket antes de deletar
aws s3 rm s3://nome-do-bucket --recursive
```

**b) Security Group em uso**
- Verificar se alguma instância ainda está usando o SG

**c) Subnet associada a recursos**
- Terminar todas as instâncias EC2 primeiro

#### Solução de Força:
```bash
# Pular recursos problemáticos
aws cloudformation continue-update-rollback --stack-name NOME_DA_STACK --resources-to-skip RECURSO_PROBLEMÁTICO
```

### 7. 🔄 Problema: "Update failed"

#### Sintomas:
- Rollback automático durante update
- Mudanças não aplicadas

#### Debugging:
```bash
# Ver eventos da stack
aws cloudformation describe-stack-events --stack-name NOME_DA_STACK
```

#### Soluções:
- Fazer updates incrementais
- Testar em ambiente separado primeiro
- Usar ChangeSets para preview:
```bash
aws cloudformation create-change-set \
  --stack-name NOME_DA_STACK \
  --template-body file://template.yaml \
  --change-set-name preview-changes
```

### 8. 📍 Problema: "Wrong region"

#### Sintomas:
- Recursos não aparecem no console
- Key pair não encontrado

#### Verificação:
```bash
# Verificar região configurada
aws configure get region

# Listar recursos em região específica
aws ec2 describe-instances --region us-east-1
```

#### Solução:
Especificar região explicitamente:
```bash
aws cloudformation create-stack --region us-east-1 ...
```

## 🛠️ Ferramentas de Debug

### 1. CloudFormation Console
- Ver eventos detalhados da stack
- Visualizar template no Designer
- Monitorar progresso em tempo real

### 2. AWS CLI
```bash
# Status da stack
aws cloudformation describe-stacks --stack-name NOME

# Eventos da stack
aws cloudformation describe-stack-events --stack-name NOME

# Recursos da stack
aws cloudformation list-stack-resources --stack-name NOME
```

### 3. CloudWatch Logs
```bash
# Ver logs de recursos
aws logs describe-log-groups
aws logs get-log-events --log-group-name /aws/lambda/FUNCAO
```

### 4. AWS Config (para compliance)
```bash
# Verificar configuração de recursos
aws configservice get-compliance-details-by-resource --resource-type AWS::S3::Bucket
```

## 📝 Checklist de Verificação

Antes de fazer deploy:

- [ ] Template validado com `cfn-lint`
- [ ] Key pair existe na região correta
- [ ] Nomes de recursos únicos (S3 buckets)
- [ ] Permissões IAM adequadas
- [ ] Região correta configurada
- [ ] Parâmetros obrigatórios preenchidos
- [ ] Billing alerts configurados

Durante problemas:

- [ ] Verificar eventos no CloudFormation Console
- [ ] Consultar CloudWatch Logs
- [ ] Validar template syntax
- [ ] Confirmar permissões IAM
- [ ] Verificar limites de conta AWS
- [ ] Testar em região diferente se necessário

## 🆘 Como Pedir Ajuda

### 1. Coletar Informações
```bash
# Exportar detalhes da stack
aws cloudformation describe-stacks --stack-name NOME > stack-details.json
aws cloudformation describe-stack-events --stack-name NOME > stack-events.json
```

### 2. Incluir no Post/Issue:
- Template CloudFormation usado
- Comandos executados
- Output completo do erro
- Região AWS
- Tipo de conta (free tier, etc.)

### 3. Lugares para Pedir Ajuda:
- **AWS Forums:** [forums.aws.amazon.com](https://forums.aws.amazon.com)
- **Stack Overflow:** Tag `amazon-web-services`
- **Reddit:** r/aws
- **Discord/Telegram:** Comunidades de AWS
- **DIO:** Fórum da plataforma

## 📚 Recursos Úteis

- [CloudFormation User Guide](https://docs.aws.amazon.com/cloudformation/)
- [CloudFormation Template Reference](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/template-reference.html)
- [cfn-lint GitHub](https://github.com/aws-cloudformation/cfn-lint)
- [AWS CLI Reference](https://docs.aws.amazon.com/cli/)
- [CloudFormation Best Practices](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/best-practices.html)

---

**💡 Dica:** Sempre mantenha backups dos seus templates e teste em ambiente de desenvolvimento antes de aplicar em produção!
