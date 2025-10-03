# Create a mermaid flowchart diagram for AWS CloudFormation architecture
diagram_code = """
flowchart TD
    A[Template YAML/JSON<br/>Define recursos AWS] --> B{CloudFormation Stack<br/>Gerencia recursos}
    B --> C[AWS Resources<br/>EC2, S3, VPC, etc.]
    A --> D[(GitHub Repository<br/>Controle de versão)]
    E[README.md<br/>Documentação] --> D
    D --> B
    
    classDef inputClass fill:#B3E5EC,stroke:#1FB8CD,stroke-width:2px
    classDef processClass fill:#FFCDD2,stroke:#DB4545,stroke-width:2px  
    classDef outputClass fill:#A5D6A7,stroke:#2E8B57,stroke-width:2px
    classDef storageClass fill:#9FA8B0,stroke:#5D878F,stroke-width:2px
    classDef docClass fill:#FFEB8A,stroke:#D2BA4C,stroke-width:2px
    
    class A inputClass
    class B processClass
    class C outputClass
    class D storageClass
    class E docClass
"""

# Create the diagram using the helper function
png_path, svg_path = create_mermaid_diagram(
    diagram_code, 
    'cloudformation_architecture.png',
    'cloudformation_architecture.svg',
    width=1400,
    height=900
)

print(f"Diagram saved as PNG: {png_path}")
print(f"Diagram saved as SVG: {svg_path}")