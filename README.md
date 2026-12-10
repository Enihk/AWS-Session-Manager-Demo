# AWS SSM Session Manager — VPC Endpoint Scenario

Connect to **private EC2 instances with no NAT Gateway and no Internet Gateway** using
AWS Systems Manager Session Manager over **VPC interface endpoints**.

- **Region:** `ap-southeast-1`
- **VPC:** 1 VPC, 3 public subnets, 3 private subnets, 3 private Ubuntu instances
- **Egress path:** AWS PrivateLink only — the instances never touch the internet

---

## 1. Install the Session Manager Plugin on your laptop

The AWS CLI can talk to the SSM service, but it needs the **Session Manager plugin**
to open an interactive shell. Install it first.

### macOS (Apple Silicon)

```bash
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/mac_arm64/session-manager-plugin.pkg" -o "session-manager-plugin.pkg"
sudo installer -pkg session-manager-plugin.pkg -target /
sudo ln -sf /usr/local/sessionmanagerplugin/bin/session-manager-plugin /usr/local/bin/session-manager-plugin
rm -rf session-manager-plugin.pkg
```

### Verify

```bash
session-manager-plugin
# -> The Session Manager plugin is installed successfully.
```

---

## 2. Architecture

![Architecture — VPC endpoint scenario](images/architecture.png)


---

## 3. How traffic flows (SSM via VPC endpoints)

![Traffic flow — VPC endpoint scenario](images/traffic.png)

Two **separate** connections meet inside the SSM service — user traffic never
enters the VPC.


**Security groups (least privilege):**

- `session_manager_sg` (on EC2): egress 443 → **referenced** `vpc_endpoint_sg` (not `0.0.0.0/0`)
- `vpc_endpoint_sg` (on the 3 endpoints): ingress 443 from the VPC CIDR; egress all (for the endpoint backend)

---

## 4. Deploy

```bash
terraform init
terraform plan
terraform apply
```

---

## 5. Terraform Outputs

After `apply`, Terraform prints something like:

```text
instance_ids = {
  "private-1" = "i-0dc8645c2ba4013ac"
  "private-2" = "i-039a8df4d71a26720"
  "private-3" = "i-063151766d16a25c1"
}

ssm_connect_commands = [
  "aws ssm start-session --target i-0dc8645cxxxxxxxxx --region ap-southeast-1",
  "aws ssm start-session --target i-039a8df4xxxxxxxxx --region ap-southeast-1",
  "aws ssm start-session --target i-06315176xxxxxxxxx --region ap-southeast-1",
]

ssm_role_arn     = "arn:aws:iam::xxxxxxxxxxxx:role/ssm-lab-session-manager-role"
vpc_id           = "vpc-xxxxxxxxxxxxxxxxx"
private_subnet_ids = ["subnet-aaa", "subnet-bbb", "subnet-ccc"]
```

---

## 6. Connect to your private EC2 instances

> **Multiple AWS profiles?** Add `--profile <name>` to every command.

### Instance 1

```bash
aws ssm start-session --target i-0dc8645cxxxxxxxxx --region ap-southeast-1
```

```text
Starting session with SessionId: you@example.com-7u95alc4od36lkd9hi7rk4xku4
$ ip addr
1: lo: <LOOPBACK,UP,LOWER_UP> ...
2: enX0: <BROADCAST,MULTICAST,UP,LOWER_UP> ...
    inet 10.0.11.25/24 metric 100 brd 10.0.11.255 scope global dynamic enX0
$ hostname
ip-10-0-11-25
```

### Instance 2

```bash
aws ssm start-session --target i-039a8df4xxxxxxxxx --region ap-southeast-1
```

```text
Starting session with SessionId: you@example.com-6fenrzlcba4qvag3ecg9gnipxi
$ ip addr
...
    inet 10.0.12.248/24 metric 100 brd 10.0.12.255 scope global dynamic enX0
```

### Instance 3

```bash
aws ssm start-session --target i-06315176xxxxxxxxx --region ap-southeast-1
```

**No SSH key pair and no inbound security-group rule is used** — access is entirely
through Session Manager.
