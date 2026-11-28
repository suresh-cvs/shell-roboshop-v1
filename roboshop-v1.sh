#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="devopssuresh.shop"
hosted_zone_id="Z08279431E2GSK4X6R27R"

for instance in $@
do
    echo "Creating EC2 instance for $instance"
done