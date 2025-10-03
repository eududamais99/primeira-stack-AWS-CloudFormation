# Script de Deploy CloudFormation para Windows PowerShell
# Projeto: Desafio DIO CloudFormation

param(
    [Parameter(Position=0)]
    [ValidateSet("s3", "ec2", "all", "list", "delete", "help")]
    [string]$Command = "help"
)

# Configurações
$StackPrefix = "dio-cloudformation"
$Region = "us-east-1"
$TemplatesDir = "templates"

function Write-Info($message) {
    Write-Host "[INFO] $message" -ForegroundColor Blue
}

function Write-Success($message) {
    Write-Host "[SUCCESS] $message" -ForegroundColor Green
}

function Write-Warning($message) {
    Write-Host "[WARNING] $message" -ForegroundColor Yellow
}

function Write-Error($message) {
    Write-Host "[ERROR] $message" -ForegroundColor Red
}

function Test-Prerequisites {
    Write-Info "Verificando pré-requisitos..."

    # Verificar AWS CLI
    try {
        aws --version | Out-Null
    } catch {
        Write-Error "AWS CLI não encontrado. Instale primeiro."
        exit 1
    }

    # Verificar credenciais
    try {
        aws sts get-caller-identity | Out-Null
    } catch {
        Write-Error "Credenciais AWS não configuradas. Execute 'aws configure'"
        exit 1
    }

    Write-Success "Pré-requisitos OK!"
}

function Deploy-S3Stack {
    $stackName = "$StackPrefix-s3-bucket"
    $templateFile = "$TemplatesDir\s3-bucket-template.yaml"

    Write-Info "Fazendo deploy da stack S3: $stackName"

    $bucketName = Read-Host "Nome do bucket (Enter para padrão)"
    if ([string]::IsNullOrEmpty($bucketName)) {
        $bucketName = "meu-bucket-cloudformation-dio"
    }

    $environment = Read-Host "Ambiente (Dev/Test/Prod) [Dev]"
    if ([string]::IsNullOrEmpty($environment)) {
        $environment = "Dev"
    }

    aws cloudformation create-stack `
        --stack-name $stackName `
        --template-body "file://$templateFile" `
        --parameters "ParameterKey=BucketName,ParameterValue=$bucketName" "ParameterKey=Environment,ParameterValue=$environment" `
        --region $Region `
        --tags "Key=Project,Value=DIO-CloudFormation" "Key=Owner,Value=$env:USERNAME"

    Write-Info "Aguardando conclusão..."
    aws cloudformation wait stack-create-complete --stack-name $stackName --region $Region

    Write-Success "Stack S3 criada!"

    # Mostrar outputs
    Write-Info "Outputs:"
    aws cloudformation describe-stacks --stack-name $stackName --region $Region --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' --output table
}

function Show-Help {
    Write-Host "Script de Deploy CloudFormation - Desafio DIO" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Uso: .\deploy.ps1 [comando]"
    Write-Host ""
    Write-Host "Comandos:"
    Write-Host "  s3     - Deploy stack S3"
    Write-Host "  ec2    - Deploy stack EC2"
    Write-Host "  all    - Deploy todas as stacks"
    Write-Host "  list   - Listar stacks"
    Write-Host "  delete - Deletar stacks"
    Write-Host "  help   - Esta ajuda"
}

# Menu principal
switch ($Command) {
    "s3" {
        Test-Prerequisites
        Deploy-S3Stack
    }
    "help" {
        Show-Help
    }
    default {
        Show-Help
    }
}
