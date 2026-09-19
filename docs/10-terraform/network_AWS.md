# AWS Network Module — NexCart

We will now create the **AWS VPC networking module**.

## 1. Module Structure

Create these files:

```text
terraform/aws/nexcart-infra/modules/vpc/
├── main.tf
├── variables.tf
└── outputs.tf
```

### Why do we need a VPC?

An AWS **VPC (Virtual Private Cloud)** provides an isolated network for NexCart resources such as:

* EKS cluster
* Worker nodes
* Load Balancers
* Private application services
* Databases and other AWS resources

Our design will use:

```text
AWS VPC
└── Public Subnets
    └── Load Balancer

└── Private Subnets
    └── EKS Worker Nodes
```

---

# 2. `main.tf`

File:

```text
terraform/aws/nexcart-infra/modules/vpc/main.tf
```

```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "vpc-nexcart-${var.environment}"
  })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "igw-nexcart-${var.environment}"
  })
}

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "snet-public-${var.environment}-${count.index + 1}"
    Type = "Public"
  })
}

resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(var.tags, {
    Name = "snet-private-${var.environment}-${count.index + 1}"
    Type = "Private"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(var.tags, {
    Name = "rt-public-${var.environment}"
  })
}

resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "rt-private-${var.environment}"
  })
}

resource "aws_route_table_association" "private" {
  count = length(aws_subnet.private)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
```

---

# 3. `variables.tf`

File:

```text
terraform/aws/nexcart-infra/modules/vpc/variables.tf
```

```hcl
variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR ranges"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR ranges"
  type        = list(string)
}

variable "availability_zones" {
  description = "AWS Availability Zones"
  type        = list(string)
}

variable "tags" {
  description = "Common AWS resource tags"
  type        = map(string)
  default     = {}
}
```

---

# 4. `outputs.tf`

File:

```text
terraform/aws/nexcart-infra/modules/vpc/outputs.tf
```

```hcl
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.main.id
}
```

---

# 5. How This Module Works

```text
VPC: 10.20.0.0/16
│
├── Internet Gateway
│
├── Public Subnet 1
│   └── Public Route Table
│
├── Public Subnet 2
│   └── Public Route Table
│
├── Private Subnet 1
│   └── Private Route Table
│
└── Private Subnet 2
    └── Private Route Table
```

| File           | Purpose                                                   |
| -------------- | --------------------------------------------------------- |
| `main.tf`      | Creates VPC, subnets, Internet Gateway, and route tables  |
| `variables.tf` | Defines input values such as CIDRs and Availability Zones |
| `outputs.tf`   | Exposes VPC and subnet IDs to other modules, such as EKS  |

## Important Production Note

This is the **initial VPC foundation**. Before deploying production EKS, we will add:

* NAT Gateway for private subnet outbound access
* Multi-AZ networking
* VPC endpoints where required
* Proper EKS subnet tags
* Network security controls
* Environment-specific CIDR ranges

For now, create these three files and run:

```powershell
terraform fmt -recursive
terraform validate
```

Tell me when you see:

```text
Success! The configuration is valid.
```
