# 📁 Estrutura do Projeto CloudFormation

```
primeira-stack-cloudformation/
├── README.md                           # Documentação principal
├── LICENSE                            # Licença do projeto  
├── .gitignore                         # Arquivos ignorados pelo Git
├── TROUBLESHOOTING.md                 # Guia de resolução de problemas
├── deploy.sh                          # Script deploy Linux/Mac
├── deploy.ps1                         # Script deploy Windows
│
├── 📁 templates/                      # Templates CloudFormation
│   ├── s3-bucket-template.yaml        # Template básico S3
│   ├── ec2-webserver-template.yaml    # Template EC2 + VPC
│   ├── parameters-dev.json            # Parâmetros para desenvolvimento
│   └── parameters-prod.json           # Parâmetros para produção
│
├── 📁 docs/                          # Documentação adicional
│   └── DEPLOYMENT-GUIDE.md           # Guia de implantação detalhado
│
├── 📁 tests/                         # Scripts de teste e validação
│   └── validate-templates.sh         # Validação de templates
│
├── 📁 images/                        # Screenshots e diagramas
│   ├── architecture-diagram.png      # Diagrama da arquitetura
│   ├── cloudformation-console.png    # Screenshot do console
│   └── resources-created.png         # Recursos criados
│
└── 📁 .github/                       # Configurações GitHub
    └── workflows/                     # GitHub Actions
        └── validate-templates.yml     # CI/CD para validação
```

## 📝 Descrição dos Arquivos

### Arquivos Principais
- **README.md**: Documentação completa do projeto com instruções detalhadas
- **deploy.sh/deploy.ps1**: Scripts automatizados para deploy das stacks
- **TROUBLESHOOTING.md**: Guia para resolução de problemas comuns

### Templates CloudFormation
- **s3-bucket-template.yaml**: Template básico para criar bucket S3 seguro
- **ec2-webserver-template.yaml**: Template completo com VPC, EC2 e servidor web
- **parameters-*.json**: Arquivos de parâmetros para diferentes ambientes

### Scripts e Validação
- **validate-templates.sh**: Script para validação de templates
- **GitHub Actions**: Workflow para validação automática em CI/CD

## 🚀 Como Usar Esta Estrutura

### 1. Preparação Inicial
```bash
# Criar repositório no GitHub
git clone https://github.com/seu-usuario/primeira-stack-cloudformation.git
cd primeira-stack-cloudformation

# Copiar todos os arquivos para o repositório
# Personalizar templates com seus parâmetros
```

### 2. Execução
```bash
# Tornar scripts executáveis
chmod +x deploy.sh
chmod +x tests/validate-templates.sh

# Executar deploy
./deploy.sh all
```

### 3. Documentação
- Adicione screenshots na pasta `images/`
- Atualize o README.md com suas experiências
- Documente problemas encontrados

## ✨ Benefícios Desta Organização

- 📋 **Organizada**: Separação clara de responsabilidades
- 🔄 **Reutilizável**: Templates parametrizados
- 🤖 **Automatizada**: Scripts de deploy e validação
- 📚 **Bem documentada**: Guias e troubleshooting
- 🔍 **Testável**: Validação automática
- 👥 **Colaborativa**: Estrutura padronizada

## 🎯 Para o Desafio DIO

Este projeto atende a todos os requisitos:
- ✅ Templates CloudFormation funcionais
- ✅ Repositório GitHub organizado
- ✅ README.md detalhado
- ✅ Documentação de aprendizados
- ✅ Screenshots organizadas
- ✅ Experiência prática documentada

---

**💡 Esta estrutura segue as melhores práticas da indústria para projetos IaC!**
