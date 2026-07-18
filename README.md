<div align="center">
  <h1>Highly Available Web Application on AWS</h1>
  
  <p>
    <strong>A robust, scalable, and highly available web application infrastructure deployed on Amazon Web Services.</strong>
  </p>

  <!-- Badges -->
  <p>
    <img src="https://img.shields.io/badge/AWS-Cloud-orange?style=for-the-badge&logo=amazon-aws" alt="AWS Cloud" />
    <img src="https://img.shields.io/badge/Linux-Administration-yellow?style=for-the-badge&logo=linux" alt="Linux" />
    <img src="https://img.shields.io/badge/Apache-Web_Server-red?style=for-the-badge&logo=apache" alt="Apache" />
    <img src="https://img.shields.io/badge/License-MIT-blue?style=for-the-badge" alt="License MIT" />
  </p>
</div>

## 📖 Project Overview

I designed and deployed a highly available, fault-tolerant web application on AWS. The core objective of this project was to construct a secure and scalable network topology using a custom Virtual Private Cloud (VPC), ensuring that the application remains responsive even during traffic spikes or instance failures. 

By leveraging Application Load Balancers and Auto Scaling Groups across multiple Availability Zones, this architecture automatically routes traffic to healthy instances and scales compute resources dynamically based on demand.

## 🏗️ Architecture Diagram

<div align="center">
  <img src="assets/Architectural-Diagram.png" alt="Architecture Diagram" width="800" />
</div>

### Architecture Explanation

The infrastructure is built inside a custom VPC with both public and private subnets distributed across multiple Availability Zones for high availability. 

1. **Internet Gateway & Route Tables:** Connects the VPC to the internet and routes incoming/outgoing traffic correctly.
2. **Application Load Balancer (ALB):** Resides in the public subnets. It receives external HTTP traffic and distributes it evenly across backend EC2 instances.
3. **Auto Scaling Group & Launch Templates:** Monitors instance health and dynamically adjusts the number of EC2 web servers to match traffic load. Instances are bootstrapped using a bash script to automatically install and start the Apache web server.
4. **Security Groups:** Enforces the principle of least privilege. The ALB only accepts HTTP traffic from the internet, and backend EC2 instances only accept traffic originating from the ALB.

## 🚀 Features

- **Custom Networking:** Fully isolated VPC with custom route tables and subnets.
- **High Availability:** Deployed across Multiple Availability Zones (Multi-AZ).
- **Load Balancing:** Application Load Balancer distributes incoming web traffic efficiently.
- **Auto Scaling:** Automatically launches or terminates EC2 instances based on health and demand.
- **Health Checks:** Target group health checks ensure traffic is only routed to healthy instances.
- **Apache Automation:** User Data scripts automatically bootstrap newly launched EC2 instances.
- **Secure Traffic Flow:** Security Groups configured to restrict direct public access to web servers.

## 🛠️ AWS Services Used

| Service | Purpose |
|---------|---------|
| **VPC** | Network isolation and custom IP addressing |
| **EC2** | Compute instances hosting the Apache Web Server |
| **Auto Scaling Group** | Dynamic scaling and instance health management |
| **Launch Templates** | Version-controlled configuration for new EC2 instances |
| **Application Load Balancer** | Layer 7 traffic routing and distribution |
| **Security Groups** | Stateful, virtual firewalls for instances and load balancers |
| **IAM** | Identity and Access Management for secure AWS resource interaction |

## ⚙️ Deployment Process

1. **VPC Setup:** Created a Custom VPC, Public/Private Subnets, Internet Gateway, and Route Tables.
2. **Security configuration:** Configured Security Groups for ALB (allow port 80 from `0.0.0.0/0`) and EC2 (allow port 80 only from ALB).
3. **Launch Template Creation:** Configured Amazon Linux AMI, instance type, Security Groups, and included the [UserData.sh](scripts/UserData.sh) bootstrapping script.
4. **Target Group & ALB:** Created a Target Group for HTTP traffic on port 80 and attached an Application Load Balancer to public subnets.
5. **Auto Scaling:** Deployed an Auto Scaling Group utilizing the Launch Template and attached it to the Target Group to ensure instances are evenly distributed across AZs.
6. **Validation:** Accessed the ALB DNS name to verify the Apache landing page and simulated instance termination to observe automated replacement.

## 📂 Repository Structure

```
.
├── assets/
│   ├── Architectural-Diagram.png
│   └── screenshots/
│       ├── Auto-Scaling-Groups.png
│       ├── EC-Instances.png
│       ├── Internet-Gateway.png
│       ├── Key-Pair.png
│       ├── Load-Balancers.png
│       ├── Route-Tables.png
│       ├── Security-Groups.png
│       ├── Subnets.png
│       ├── Target-Groups.png
│       └── VPC.png
├── scripts/
│   └── UserData.sh          # EC2 bootstrap script for Apache installation
├── .gitignore
├── LICENSE
└── README.md
```

## ⚠️ Challenges & Troubleshooting

During the deployment phase, I encountered a critical issue where **Auto Scaling instances continuously failed health checks** and were being repeatedly terminated and replaced.

**Root Cause:**
Upon investigating the EC2 system logs, I discovered that instances could not reach the Amazon Linux package repositories. Because the instances were launched into public subnets that were *not* configured to automatically assign Public IPv4 addresses, they lacked internet connectivity. Consequently, the Apache installation in the User Data script failed, causing Target Group health checks to fail.

**Resolution:**
1. Navigated to the VPC Subnet settings and enabled **Auto-assign public IPv4 address** for all public subnets.
2. Terminated the existing unhealthy instances manually.
3. The Auto Scaling Group detected the terminations and automatically launched replacement instances.
4. The new instances successfully received public IPs, downloaded the Apache packages, completed bootstrapping, and passed all health checks.

## 🔒 Security Considerations

- **Principle of Least Privilege:** IAM roles and policies were strictly scoped to required actions.
- **Network Isolation:** EC2 backend instances are not directly exposed to the internet. Direct public access is blocked.
- **Controlled Inbound Traffic:** The Application Load Balancer is the only resource accepting HTTP traffic from the open internet, proxying it securely to the Target Group.

## 🔮 Future Improvements

To take this architecture to the next level and prepare for production environments, the following improvements can be implemented:
- **HTTPS/SSL:** Integrate AWS Certificate Manager (ACM) to encrypt traffic in transit.
- **Custom Domain:** Use Amazon Route 53 to route a custom domain name to the ALB.
- **Private Instances & NAT Gateway:** Move EC2 web servers to private subnets and use a NAT Gateway for outbound internet access to enhance security.
- **Infrastructure as Code (IaC):** Migrate the manual deployment process to **CloudFormation** or **Terraform** for repeatable, version-controlled infrastructure.
- **CI/CD Pipeline:** Implement GitHub Actions or AWS CodePipeline for automated deployments.
- **Monitoring & Alarms:** Integrate CloudWatch custom metrics and alarms for enhanced observability.

---

### Screenshots

<details>
<summary>Click to view AWS Console Screenshots</summary>
<br>

| Resource | Screenshot |
|----------|------------|
| VPC | <img src="assets/screenshots/VPC.png" width="400"> |
| Subnets | <img src="assets/screenshots/Subnets.png" width="400"> |
| Route Tables | <img src="assets/screenshots/Route-Tables.png" width="400"> |
| Internet Gateway | <img src="assets/screenshots/Internet-Gateway.png" width="400"> |
| Security Groups | <img src="assets/screenshots/Security-Groups.png" width="400"> |
| Key Pair | <img src="assets/screenshots/Key-Pair.png" width="400"> |
| EC2 Instances | <img src="assets/screenshots/EC-Instances.png" width="400"> |
| Target Groups | <img src="assets/screenshots/Target-Groups.png" width="400"> |
| Load Balancers | <img src="assets/screenshots/Load-Balancers.png" width="400"> |
| Auto Scaling Groups | <img src="assets/screenshots/Auto-Scaling-Groups.png" width="400"> |

</details>

---

<p align="center">
  <b>Developed by Royston Fernandes</b><br>
  Aspiring AWS Cloud Engineer
</p>
