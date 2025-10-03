# Vou criar exemplos de templates CloudFormation para o usuário

# Template básico para um bucket S3
s3_template = """AWSTemplateFormatVersion: '2010-09-09'
Description: 'Primeira Stack AWS CloudFormation - Bucket S3 com configurações de segurança'

Parameters:
  BucketName:
    Type: String
    Description: Nome do bucket S3 (deve ser único globalmente)
    Default: meu-primeiro-bucket-cloudformation-dio
    MinLength: 3
    MaxLength: 63

  Environment:
    Type: String
    Description: Ambiente de implantação
    Default: Dev
    AllowedValues:
      - Dev
      - Prod
      - Test

Resources:
  MyS3Bucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: !Sub '${BucketName}-${Environment}-${AWS::AccountId}'
      AccessControl: Private
      PublicAccessBlockConfiguration:
        BlockPublicAcls: true
        BlockPublicPolicy: true
        IgnorePublicAcls: true
        RestrictPublicBuckets: true
      BucketEncryption:
        ServerSideEncryptionConfiguration:
          - ServerSideEncryptionByDefault:
              SSEAlgorithm: AES256
      VersioningConfiguration:
        Status: Enabled
      NotificationConfiguration:
        CloudWatchConfigurations:
          - Event: s3:ObjectCreated:*
            CloudWatchConfiguration:
              LogGroupName: !Ref S3LogGroup

  S3LogGroup:
    Type: AWS::Logs::LogGroup
    Properties:
      LogGroupName: !Sub '/aws/s3/${BucketName}-${Environment}-logs'
      RetentionInDays: 30

Outputs:
  BucketName:
    Description: Nome do bucket S3 criado
    Value: !Ref MyS3Bucket
    Export:
      Name: !Sub '${AWS::StackName}-BucketName'
  
  BucketArn:
    Description: ARN do bucket S3
    Value: !GetAtt MyS3Bucket.Arn
    Export:
      Name: !Sub '${AWS::StackName}-BucketArn'
  
  BucketURL:
    Description: URL do bucket S3
    Value: !Sub 'https://${MyS3Bucket}.s3.${AWS::Region}.amazonaws.com'
"""

# Template mais avançado com EC2 e VPC
ec2_template = """AWSTemplateFormatVersion: '2010-09-09'
Description: 'Stack AWS CloudFormation - Instância EC2 com VPC personalizada'

Parameters:
  InstanceType:
    Type: String
    Description: Tipo da instância EC2
    Default: t2.micro
    AllowedValues:
      - t2.micro
      - t2.small
      - t2.medium
    ConstraintDescription: Deve ser um tipo de instância válido

  KeyName:
    Type: AWS::EC2::KeyPair::KeyName
    Description: Nome do par de chaves EC2 existente
    ConstraintDescription: Deve ser um par de chaves existente

  SSHLocation:
    Type: String
    Description: Endereço IP permitido para SSH
    Default: 0.0.0.0/0
    AllowedPattern: '^[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}\\.[0-9]{1,3}/[0-9]{1,2}$'

Mappings:
  AWSInstanceType2Arch:
    t2.micro:
      Arch: HVM64
    t2.small:
      Arch: HVM64
    t2.medium:
      Arch: HVM64
  
  AWSRegionArch2AMI:
    us-east-1:
      HVM64: ami-0abcdef1234567890
    us-west-2:
      HVM64: ami-0abcdef1234567890
    eu-west-1:
      HVM64: ami-0abcdef1234567890

Resources:
  VPC:
    Type: AWS::EC2::VPC
    Properties:
      CidrBlock: 10.0.0.0/16
      EnableDnsSupport: true
      EnableDnsHostnames: true
      Tags:
        - Key: Name
          Value: CloudFormation-VPC

  InternetGateway:
    Type: AWS::EC2::InternetGateway
    Properties:
      Tags:
        - Key: Name
          Value: CloudFormation-IGW

  InternetGatewayAttachment:
    Type: AWS::EC2::VPCGatewayAttachment
    Properties:
      InternetGatewayId: !Ref InternetGateway
      VpcId: !Ref VPC

  PublicSubnet:
    Type: AWS::EC2::Subnet
    Properties:
      VpcId: !Ref VPC
      AvailabilityZone: !Select [0, !GetAZs '']
      CidrBlock: 10.0.1.0/24
      MapPublicIpOnLaunch: true
      Tags:
        - Key: Name
          Value: Public Subnet

  PublicRouteTable:
    Type: AWS::EC2::RouteTable
    Properties:
      VpcId: !Ref VPC
      Tags:
        - Key: Name
          Value: Public Routes

  DefaultPublicRoute:
    Type: AWS::EC2::Route
    DependsOn: InternetGatewayAttachment
    Properties:
      RouteTableId: !Ref PublicRouteTable
      DestinationCidrBlock: 0.0.0.0/0
      GatewayId: !Ref InternetGateway

  PublicSubnetRouteTableAssociation:
    Type: AWS::EC2::SubnetRouteTableAssociation
    Properties:
      RouteTableId: !Ref PublicRouteTable
      SubnetId: !Ref PublicSubnet

  WebServerSecurityGroup:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupName: CloudFormation-WebServer-SG
      GroupDescription: Acesso SSH e HTTP
      VpcId: !Ref VPC
      SecurityGroupIngress:
        - IpProtocol: tcp
          FromPort: 22
          ToPort: 22
          CidrIp: !Ref SSHLocation
        - IpProtocol: tcp
          FromPort: 80
          ToPort: 80
          CidrIp: 0.0.0.0/0
      Tags:
        - Key: Name
          Value: CloudFormation-WebServer-SG

  WebServerInstance:
    Type: AWS::EC2::Instance
    Properties:
      InstanceType: !Ref InstanceType
      KeyName: !Ref KeyName
      ImageId: !FindInMap [AWSRegionArch2AMI, !Ref 'AWS::Region', !FindInMap [AWSInstanceType2Arch, !Ref InstanceType, Arch]]
      SubnetId: !Ref PublicSubnet
      SecurityGroupIds:
        - !Ref WebServerSecurityGroup
      Tags:
        - Key: Name
          Value: CloudFormation-WebServer
      UserData:
        Fn::Base64: !Sub |
          #!/bin/bash
          yum update -y
          yum install -y httpd
          systemctl start httpd
          systemctl enable httpd
          echo "<h1>Servidor Web criado via AWS CloudFormation!</h1>" > /var/www/html/index.html
          echo "<p>Stack: ${AWS::StackName}</p>" >> /var/www/html/index.html

Outputs:
  WebsiteURL:
    Description: URL do servidor web
    Value: !Sub 'http://${WebServerInstance.PublicDnsName}'
    Export:
      Name: !Sub '${AWS::StackName}-WebsiteURL'
  
  InstanceId:
    Description: ID da instância EC2
    Value: !Ref WebServerInstance
    Export:
      Name: !Sub '${AWS::StackName}-InstanceId'
"""

# Salvando os templates
with open('s3-bucket-template.yaml', 'w', encoding='utf-8') as f:
    f.write(s3_template)

with open('ec2-webserver-template.yaml', 'w', encoding='utf-8') as f:
    f.write(ec2_template)

print("✅ Templates CloudFormation criados com sucesso!")
print("\nArquivos gerados:")
print("1. s3-bucket-template.yaml - Template básico para bucket S3")
print("2. ec2-webserver-template.yaml - Template avançado com EC2 e VPC")
print("\nEsses templates estão prontos para uso no seu projeto CloudFormation!")