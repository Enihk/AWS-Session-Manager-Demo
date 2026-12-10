# AWS SSM Session Manager — NAT Gateway Scenario

Connect to **private EC2 instances through a NAT Gateway** using AWS Systems Manager Session Manager. Instances have **no public IP and no inbound access** — the SSM Agent dials *out* through the NAT Gateway to the public SSM endpoints.

- **Region:** `ap-southeast-1`
- **VPC:** 1 VPC, 3 public subnets, 3 private subnets, 3 private Ubuntu instances
- **Egress:** EC2 → NAT Gateway (public subnet 1) → Internet Gateway → public SSM endpoint

## 1. Install the Session Manager Plugin

### macOS (Homebrew — recommended)
```bash
brew install --cask session-manager-plugin

# If macOS blocks it:
sudo xattr -r -d com.apple.quarantine /usr/local/bin/session-manager-plugin
```


## 2. Architecture

![Architecture Diagram](https://images/Architecture-nat.png)

VPC with 3 public subnets + IGW + NAT Gateway in public subnet 1; 3 private subnets each with their own route table (`0.0.0.0/0` → NAT); 3 EC2 instances.

## 3. Traffic Flow

![Traffic Flow Diagram](https://images/Traffic-nat.png)

The instance initiates the connection outbound (TCP 443). NAT/IGW are on the instance's outbound path only — nothing is exposed inbound.

> **Requirement:** Every private route table must have `0.0.0.0/0` → NAT, otherwise SSM Agent cannot reach the public endpoints (`TargetNotConnected`).

## 4. Deploy

```bash
terraform init
terraform plan
terraform apply
```

## 5. Outputs

```text
instance_ids = { 
  "private-1" = "i-...", 
  "private-2" = "i-...", 
  "private-3" = "i-..." 
}
ssm_connect_commands = [
  "aws ssm start-session --target i-... --region ap-southeast-1",
  ...
]
nat_gateway_id = "nat-..."
```

## 6. Connect

Multiple AWS profiles? Add `--profile <name>`.

```bash
aws ssm start-session --target <instance-id> --region ap-southeast-1
```

Example session output:
```text
Starting session with SessionId: you@example.com-...
$ ip addr
    inet 10.0.11.25/24 ... enX0
$ hostname
ip-10-0-11-25
```

No SSH key pair and no inbound security-group rule is used.