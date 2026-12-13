# Submission

Fork URL: https://github.com/bipusa/devops-lab-terraform-vpc-module

## Files to commit

- [ ] `terraform/` with your root module and `modules/network/`

## Questions

Answer in your own words. Where a question asks for output, paste it in a code block.

### Q1. Paste the plan for adding the `qa` environment. How many resources, which addresses? Then paste the plan for removing it again. Why is `for_each` over a map safer than `count` for this?

**Your answer:**
``` text
Plan: 9 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  ~ vpc_ids = {
      + qa      = (known after apply)
        # (2 unchanged attributes hidden)
    }
```
Terraform is now adding 9 resources with resource addresses starting with "module.network[qa]" . This is belonging to the qa environment while the existing dev and staging environments remain unchanged.

```text
Plan: 0 to add, 0 to change, 9 to destroy.

Changes to Outputs:
  ~ vpc_ids = {
      - qa      = "vpc-0b67a0d0dbdaa1de7"
        # (2 unchanged attributes hidden)
    }
```
Terraform has not destroyed only the 9 resources only belonging to qa, without modifying dev or staging.

"for_each" has unique map keys as stable identifies for module instances: like 
module.network["dev"]
module.network["staging"]
module.network["qa"]
So adding or removing a key doesnot change the addresses of the remaining module instances. 

Whereas, in count, its uses numerical index:
module.network[0]
module.network[1]
module.network[2]
So here, remobing an element from the middle of a list can shift the index, causing Terraform to replace or modify existing resources.



### Q2. You first wrote `count` for the subnets and then removed the first availability zone. What did the plan want to do to the other subnets, and why? How does `for_each` avoid it?

**Your answer:**

When I removed the first availabilty zone, terraform wanted to update the first two resources and destroy the last one when using count because count uses the position of each item in the list. When I removed the first item, the remaining items shifted to new positions, and Terraform treated them as changes to existing resources.

Whereas with for_each, Terraform uses the actual availability zone name instead of its positions in the list. So when I removed us-east-1a, Terraform only wanted to destroy the specific resouce and left the other two unchanged.



### Q3. Paste the output of `./verify.sh`. It must end with **ALL CHECKS PASSED**.

**Your answer:**

```text
thapa@LAPTOP-3B7GEKI2:~/devops-lab-terraform-vpc-module$ ./verify.sh
== The module ==
PASS  terraform/modules/network has main.tf, variables.tf and outputs.tf
PASS  variable name has a type and a description
PASS  variable cidr has a type and a description
PASS  variable az_count has a type and a description
PASS  variable enable_nat has a type and a description
PASS  validation blocks on name, cidr and az_count (at least 3)
PASS  enable_nat defaults to false
PASS  subnets use for_each (not count) and cidrsubnet()
PASS  the NAT gateway is conditional (count = var.enable_nat ...)
PASS  outputs: vpc_id, public_subnet_ids and private_subnet_ids
== The root configuration ==
PASS  the module is called once, with for_each over var.environments
PASS  terraform fmt -check is clean
PASS  terraform validate passes
PASS  a CIDR outside /16-/20 is rejected by your validation (try /8)
PASS  no state file, .terraform/ or tfvars committed
PASS  no AWS keys in the repository
== The networks in AWS ==
Your handle (from your IAM user name): bipusa
PASS  exactly two VPCs, for dev and staging (qa was added and removed again)
PASS  dev is 10.10.0.0/16 and staging is 10.20.0.0/16
PASS  dev: 2 public and 2 private subnets in 2 availability zones, all /24 inside the VPC
PASS  dev: the public subnets route to the internet gateway, the private ones do not
PASS  staging: 2 public and 2 private subnets in 2 availability zones, all /24 inside the VPC
PASS  staging: the public subnets route to the internet gateway, the private ones do not
PASS  no NAT Gateway exists (enable_nat is off)
== Terraform state ==
PASS  the state tracks both environments, and only those
PASS  terraform plan finds nothing to change

ALL CHECKS PASSED (25/25)
```

### Q4. **Tear down.** Paste the output of `./verify-teardown.sh`. It must end with **TEARDOWN VERIFIED**.

**Your answer:**

``` text
thapa@LAPTOP-3B7GEKI2:~/devops-lab-terraform-vpc-module$ ./verify-teardown.sh
Checking account 686699774218, region us-east-1
Your handle: bipusa
PASS  no VPC tagged lab=terraform-vpc-module and student=bipusa
PASS  no NAT Gateway tagged lab=terraform-vpc-module and student=bipusa (they bill every hour)
PASS  no Elastic IP tagged lab=terraform-vpc-module and student=bipusa
PASS  no internet gateway tagged lab=terraform-vpc-module and student=bipusa
PASS  no subnet tagged lab=terraform-vpc-module and student=bipusa
PASS  no state file left in terraform/

TEARDOWN VERIFIED (6/6) in account 686699774218
```
