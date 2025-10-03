# 🚀 Minha Primeira Stack AWS CloudFormation

## 📋 Descrição do Projeto

Este repositório contém minha primeira implementação de **Infrastructure as Code (IaC)** utilizando AWS CloudFormation, desenvolvido como parte do desafio da **Digital Innovation One (DIO)**. O projeto demonstra a criação e gerenciamento de recursos AWS através de templates declarativos.

## 🎯 Objetivos de Aprendizagem

- ✅ Aplicar conceitos de Infrastructure as Code (IaC)
- ✅ Implementar templates CloudFormation em YAML
- ✅ Gerenciar recursos AWS de forma automatizada
- ✅ Documentar processos técnicos de forma clara
- ✅ Utilizar o GitHub como ferramenta de versionamento

## 🏗️ Arquitetura

O projeto implementa uma arquitetura básica na AWS contendo:

### Template 1: Bucket S3 Seguro
- **Bucket S3** com configurações de segurança
- **Criptografia** habilitada (AES256)
- **Versionamento** ativado
- **Bloqueio de acesso público**
- **CloudWatch Logs** para monitoramento

### Template 2: Servidor Web EC2
- **VPC personalizada** com sub-rede pública
- **Internet Gateway** para acesso à internet
- **Instância EC2** com servidor Apache
- **Security Group** configurado para SSH e HTTP
- **Elastic IP** para IP público fixo

## 📁 Estrutura do Repositório

```
├── README.md                    # Documentação principal
├── templates/                   # Templates CloudFormation
│   ├── s3-bucket-template.yaml  # Template para bucket S3
│   └── ec2-webserver-template.yaml # Template para servidor web
├── images/                      # Capturas de tela e diagramas
│   ├── architecture-diagram.png
│   ├── cloudformation-console.png
│   └── resources-created.png
├── docs/                        # Documentação adicional
│   ├── deployment-guide.md      # Guia de implantação
│   └── troubleshooting.md       # Resolução de problemas
└── scripts/                     # Scripts auxiliares
    └── deploy-stack.sh          # Script de deploy automatizado
```

## 🛠️ Tecnologias Utilizadas

![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![CloudFormation](https://img.shields.io/badge/CloudFormation-FF4F8B?style=for-the-badge)
![YAML](https://img.shields.io/badge/yaml-%23ffffff.svg?style=for-the-badge&logo=yaml&logoColor=151515)
![Git](https://img.shields.io/badge/git-%23F05033.svg?style=for-the-badge&logo=git&logoColor=white)

- **AWS CloudFormation** - Serviço de IaC
- **Amazon S3** - Armazenamento de objetos
- **Amazon EC2** - Computação em nuvem
- **Amazon VPC** - Rede virtual privada
- **YAML** - Linguagem de marcação para templates
- **Git/GitHub** - Controle de versão

## 🚀 Como Executar

### Pré-requisitos

1. **Conta AWS** ativa com permissões adequadas
2. **AWS CLI** instalado e configurado
3. **Par de chaves EC2** criado na região desejada

### Instalação e Configuração

1. **Clone o repositório:**
```bash
git clone https://github.com/seu-usuario/primeira-stack-cloudformation.git
cd primeira-stack-cloudformation
```

2. **Configure suas credenciais AWS:**
```bash
aws configure
```

3. **Execute o deploy do template S3:**
```bash
aws cloudformation create-stack \
  --stack-name meu-primeiro-s3-stack \
  --template-body file://templates/s3-bucket-template.yaml \
  --parameters ParameterKey=BucketName,ParameterValue=meu-bucket-unico \
               ParameterKey=Environment,ParameterValue=Dev
```

4. **Execute o deploy do template EC2:**
```bash
aws cloudformation create-stack \
  --stack-name meu-servidor-web-stack \
  --template-body file://templates/ec2-webserver-template.yaml \
  --parameters ParameterKey=KeyName,ParameterValue=minha-chave \
               ParameterKey=SSHLocation,ParameterValue=SEU.IP.AQUI.0/32
```

### Verificação

1. **Acesse o Console AWS CloudFormation**
2. **Verifique se as stacks foram criadas com sucesso**
3. **Teste o acesso ao servidor web via URL fornecida nos Outputs**

## 📊 Recursos Criados

### Stack S3:
- 1x Bucket S3 com configurações de segurança
- 1x CloudWatch Log Group
- Políticas de criptografia e versionamento

### Stack EC2:
- 1x VPC (10.0.0.0/16)
- 1x Internet Gateway
- 1x Sub-rede pública (10.0.1.0/24)
- 1x Route Table
- 1x Security Group
- 1x Instância EC2 (t2.micro)
- 1x Servidor Apache configurado

## 🧪 Testes Realizados

### ✅ Testes de Funcionalidade
- [x] Criação bem-sucedida das stacks
- [x] Recursos provisionados corretamente
- [x] Conectividade SSH funcionando
- [x] Servidor web acessível via HTTP
- [x] Bucket S3 com configurações de segurança aplicadas

### ✅ Testes de Segurança
- [x] Bucket S3 com acesso público bloqueado
- [x] Security Group restringindo acesso SSH
- [x] Criptografia habilitada no S3
- [x] Logs de auditoria configurados

### ✅ Testes de Limpeza
- [x] Exclusão das stacks sem erros
- [x] Remoção completa dos recursos
- [x] Verificação de custos zerados

## 📈 Monitoramento

### CloudWatch Metrics
- Utilização da instância EC2
- Requisições HTTP ao servidor web
- Operações no bucket S3

### Logs
- Logs do servidor Apache em `/var/log/httpd/`
- CloudWatch Logs para atividades do S3
- CloudTrail para auditoria das ações

## 💡 Lições Aprendidas

1. **Planejamento é fundamental** - Definir a arquitetura antes de escrever o template
2. **Parâmetros tornam templates flexíveis** - Permitem reutilização em diferentes ambientes
3. **Outputs facilitam integração** - Essenciais para conectar diferentes stacks
4. **Segurança desde o início** - Configurar security groups e criptografia desde o template
5. **Documentação é crucial** - README detalhado facilita manutenção e colaboração

## 🔄 Próximos Passos

- [ ] Implementar CI/CD com GitHub Actions
- [ ] Adicionar templates para RDS e Lambda
- [ ] Configurar monitoramento avançado com CloudWatch
- [ ] Implementar testes automatizados dos templates
- [ ] Explorar nested stacks para arquiteturas complexas

## 🤝 Contribuindo

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📝 Licença

Este projeto está licenciado sob a MIT License - veja o arquivo [LICENSE](LICENSE) para detalhes.

## 👨‍💻 Autor

**Seu Nome**
- GitHub: [@eududamais99](https://github.com/eududamais99)
- LinkedIn: [Maria Eduarda de Souza](https://www.linkedin.com/in/maria-eduarda-de-souza-9540b6143/)
- Email: seu.email@exemplo.com

## 🎓 Referências

- [AWS CloudFormation Documentation](https://docs.aws.amazon.com/cloudformation/)
- [AWS CloudFormation Template Reference](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/template-reference.html)
- [AWS Best Practices for CloudFormation](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/best-practices.html)
- [Digital Innovation One](https://dio.me)

## 📸 Screenshots

### Arquitetura do Projeto
![Arquitetura](images/architecture-diagram.png)

### CloudFormation Console
![Console](images/cloudformation-console.png)

### Recursos Criados
![Recursos](images/resources-created.png)

---

⭐ **Se este projeto te ajudou, considera dar uma estrela no repositório!**

![Profile Views](https://komarev.com/ghpvc/?username=seu-usuario&color=blue)
![Stars](https://img.shields.io/github/stars/seu-usuario/primeira-stack-cloudformation?style=social)
![Forks](https://img.shields.io/github/forks/seu-usuario/primeira-stack-cloudformation?style=social)

**Desenvolvido com ❤️ como parte do desafio DIO**
