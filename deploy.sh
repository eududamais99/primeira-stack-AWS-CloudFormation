#!/bin/bash

# Script de Deploy Automatizado para Projeto CloudFormation DIO
# Autor: Seu Nome
# Data: $(date)

set -e  # Para em caso de erro

# Configurações
STACK_NAME_PREFIX="dio-cloudformation"
REGION="us-east-1"
TEMPLATES_DIR="templates"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funções auxiliares
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Função para verificar pré-requisitos
check_prerequisites() {
    print_info "Verificando pré-requisitos..."

    # Verificar AWS CLI
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI não está instalado. Instale primeiro."
        exit 1
    fi

    # Verificar credenciais AWS
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "Credenciais AWS não configuradas. Execute 'aws configure'"
        exit 1
    fi

    # Verificar se templates existem
    if [ ! -f "$TEMPLATES_DIR/s3-bucket-template.yaml" ]; then
        print_error "Template S3 não encontrado em $TEMPLATES_DIR/s3-bucket-template.yaml"
        exit 1
    fi

    print_success "Todos os pré-requisitos atendidos!"
}

# Função para deploy do bucket S3
deploy_s3_stack() {
    local stack_name="${STACK_NAME_PREFIX}-s3-bucket"
    local template_file="$TEMPLATES_DIR/s3-bucket-template.yaml"

    print_info "Fazendo deploy da stack S3: $stack_name"

    # Parâmetros personalizáveis
    read -p "Nome do bucket (deixe vazio para usar padrão): " bucket_name
    if [ -z "$bucket_name" ]; then
        bucket_name="meu-bucket-cloudformation-dio"
    fi

    read -p "Ambiente (Dev/Test/Prod) [Dev]: " environment
    environment=${environment:-Dev}

    # Executar deploy
    aws cloudformation create-stack \
        --stack-name "$stack_name" \
        --template-body "file://$template_file" \
        --parameters ParameterKey=BucketName,ParameterValue="$bucket_name" \
                     ParameterKey=Environment,ParameterValue="$environment" \
        --region "$REGION" \
        --tags Key=Project,Value=DIO-CloudFormation \
               Key=Owner,Value="$USER"

    print_info "Aguardando conclusão do deploy da stack S3..."
    aws cloudformation wait stack-create-complete --stack-name "$stack_name" --region "$REGION"

    print_success "Stack S3 criada com sucesso!"

    # Mostrar outputs
    print_info "Outputs da stack S3:"
    aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --region "$REGION" \
        --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
        --output table
}

# Função para deploy do servidor EC2
deploy_ec2_stack() {
    local stack_name="${STACK_NAME_PREFIX}-ec2-webserver"
    local template_file="$TEMPLATES_DIR/ec2-webserver-template.yaml"

    print_info "Fazendo deploy da stack EC2: $stack_name"

    # Listar key pairs disponíveis
    print_info "Key pairs disponíveis:"
    aws ec2 describe-key-pairs --region "$REGION" --query 'KeyPairs[*].KeyName' --output table

    read -p "Nome da key pair: " key_name
    if [ -z "$key_name" ]; then
        print_error "Key pair é obrigatório!"
        return 1
    fi

    read -p "Seu IP para acesso SSH (formato: 1.2.3.4/32): " ssh_location
    if [ -z "$ssh_location" ]; then
        ssh_location="0.0.0.0/0"
        print_warning "Usando 0.0.0.0/0 (qualquer IP). Recomendado restringir para seu IP."
    fi

    read -p "Tipo da instância [t2.micro]: " instance_type
    instance_type=${instance_type:-t2.micro}

    # Executar deploy
    aws cloudformation create-stack \
        --stack-name "$stack_name" \
        --template-body "file://$template_file" \
        --parameters ParameterKey=KeyName,ParameterValue="$key_name" \
                     ParameterKey=SSHLocation,ParameterValue="$ssh_location" \
                     ParameterKey=InstanceType,ParameterValue="$instance_type" \
        --region "$REGION" \
        --tags Key=Project,Value=DIO-CloudFormation \
               Key=Owner,Value="$USER"

    print_info "Aguardando conclusão do deploy da stack EC2..."
    aws cloudformation wait stack-create-complete --stack-name "$stack_name" --region "$REGION"

    print_success "Stack EC2 criada com sucesso!"

    # Mostrar outputs
    print_info "Outputs da stack EC2:"
    aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --region "$REGION" \
        --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
        --output table
}

# Função para listar stacks
list_stacks() {
    print_info "Stacks CloudFormation existentes:"
    aws cloudformation list-stacks \
        --region "$REGION" \
        --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
        --query 'StackSummaries[?contains(StackName, `'"$STACK_NAME_PREFIX"'`)].{Nome:StackName,Status:StackStatus,Criado:CreationTime}' \
        --output table
}

# Função para deletar stacks
delete_stacks() {
    print_warning "Esta ação irá deletar TODAS as stacks do projeto!"
    read -p "Tem certeza? (yes/no): " confirm

    if [ "$confirm" = "yes" ]; then
        local stacks=$(aws cloudformation list-stacks \
            --region "$REGION" \
            --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
            --query 'StackSummaries[?contains(StackName, `'"$STACK_NAME_PREFIX"'`)].StackName' \
            --output text)

        for stack in $stacks; do
            print_info "Deletando stack: $stack"
            aws cloudformation delete-stack --stack-name "$stack" --region "$REGION"
        done

        print_success "Comando de deleção enviado para todas as stacks!"
        print_info "Use 'list' para verificar o progresso da deleção."
    else
        print_info "Operação cancelada."
    fi
}

# Função de ajuda
show_help() {
    echo "Script de Deploy CloudFormation - Desafio DIO"
    echo ""
    echo "Uso: $0 [comando]"
    echo ""
    echo "Comandos disponíveis:"
    echo "  s3          - Deploy da stack S3 bucket"
    echo "  ec2         - Deploy da stack EC2 webserver"
    echo "  all         - Deploy de todas as stacks"
    echo "  list        - Listar stacks existentes"
    echo "  delete      - Deletar todas as stacks do projeto"
    echo "  help        - Mostrar esta ajuda"
    echo ""
    echo "Exemplos:"
    echo "  $0 all      # Deploy completo"
    echo "  $0 s3       # Apenas bucket S3"
    echo "  $0 list     # Ver stacks criadas"
}

# Menu principal
main() {
    echo "=================================================="
    echo "🚀 Deploy Automatizado CloudFormation DIO"
    echo "=================================================="

    case "${1:-help}" in
        "s3")
            check_prerequisites
            deploy_s3_stack
            ;;
        "ec2")
            check_prerequisites
            deploy_ec2_stack
            ;;
        "all")
            check_prerequisites
            deploy_s3_stack
            echo ""
            deploy_ec2_stack
            ;;
        "list")
            list_stacks
            ;;
        "delete")
            delete_stacks
            ;;
        "help"|*)
            show_help
            ;;
    esac
}

# Executar função principal com todos os argumentos
main "$@"
