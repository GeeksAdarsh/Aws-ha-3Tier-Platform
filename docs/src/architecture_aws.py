"""
Simple one-page AWS architecture diagram for Project 2 (HA 3-tier).
Same visual style as Project 1: AWS icons, dashed boxes, numbered flow.
"""

from diagrams import Cluster, Diagram, Edge, Node
from diagrams.aws.compute import EC2, AutoScaling
from diagrams.aws.database import RDS
from diagrams.aws.network import (
    ALB,
    CloudFront,
    InternetGateway,
    NATGateway,
    Route53,
)
from diagrams.aws.security import SecretsManager, WAF
from diagrams.aws.storage import S3
from diagrams.onprem.client import Users

Node._height = 1.55

INK = "#232F3E"
ORANGE = "#FF9900"
GREEN = "#248814"
BLUE = "#147EBA"
GREY = "#5A6B7B"

graph_attr = {
    "fontsize": "22",
    "fontname": "Segoe UI,Helvetica,Arial,sans-serif",
    "bgcolor": "white",
    "pad": "0.4",
    "nodesep": "0.5",
    "ranksep": "1.0",
    "splines": "spline",
}
node_attr = {
    "fontsize": "11",
    "fontname": "Segoe UI,Helvetica,Arial,sans-serif",
    "fontcolor": INK,
}
edge_attr = {
    "fontsize": "12",
    "fontname": "Segoe UI,Helvetica,Arial,sans-serif",
    "color": INK,
    "penwidth": "1.5",
}


def box(label, colour, style="dashed", bg="white"):
    return {
        "label": label,
        "labeljust": "l",
        "fontsize": "14",
        "fontname": "Segoe UI,Helvetica,Arial,sans-serif",
        "fontcolor": colour,
        "pencolor": colour,
        "penwidth": "2",
        "style": style,
        "bgcolor": bg,
        "margin": "12",
    }


def row(*nodes):
    for a, b in zip(nodes, nodes[1:]):
        a >> Edge(style="invis") >> b


def n(num, text="", spine=False):
    return Edge(
        label=f" {num} {text} ",
        fontcolor=ORANGE,
        fontsize="12",
        constraint="true" if spine else "false",
    )


with Diagram(
    "Highly Available 3-Tier Web Platform",
    filename="docs/architecture",
    show=False,
    direction="LR",
    outformat=["png", "svg"],
    graph_attr=graph_attr,
    node_attr=node_attr,
    edge_attr=edge_attr,
):
    users = Users("Users\n(browser)")

    with Cluster("AWS Cloud", graph_attr=box("AWS Cloud  ·  ap-south-1", INK, style="solid")):

        with Cluster("edge", graph_attr=box("1  Edge (public entry)", GREY, bg="#F7FAFF")):
            # Route53 optional — shown for story completeness
            dns = Route53("Route 53\n(optional domain)")
            cdn = CloudFront("CloudFront\nHTTPS")
            waf = WAF("AWS WAF\nSQLi · XSS · rate")
            row(dns, cdn, waf)

        with Cluster("vpc", graph_attr=box("VPC 10.0.0.0/16  ·  2 Availability Zones", GREEN, style="solid", bg="#F5FFF3")):

            with Cluster("public", graph_attr=box("Public subnets", BLUE, style="solid", bg="#F2F9FF")):
                igw = InternetGateway("Internet\nGateway")
                alb = ALB("Application\nLoad Balancer")
                nat = NATGateway("NAT Gateway\n(1 · cost trade-off)")
                row(igw, alb, nat)

            with Cluster("app", graph_attr=box("Private app subnets", GREY, bg="#FFFBF4")):
                asg = AutoScaling("Auto Scaling\nmin 2 · max 4")
                ec2 = EC2("EC2 PHP\nno public IP · no SSH")
                row(asg, ec2)

            with Cluster("data", graph_attr=box("Private DB subnets (no internet route)", GREY, bg="#FAF8FF")):
                rds = RDS("RDS MySQL\n(+ Multi-AZ on demo day)")
                secrets = SecretsManager("Secrets Manager\nDB password")
                row(rds, secrets)

        with Cluster("static", graph_attr=box("2  Static content", GREY, bg="#FFFCF5")):
            s3 = S3("S3 bucket\nprivate · OAC only")

    # Spine left → right
    users >> n(1, "HTTPS", spine=True) >> cdn
    cdn >> n(2, "WAF check", spine=True) >> waf
    waf >> n(3, "to ALB", spine=True) >> alb
    alb >> n(4, "health + balance", spine=True) >> ec2
    ec2 >> n(5, "SQL 3306", spine=True) >> rds

    # Supporting
    dns >> Edge(constraint="false", style="dotted", label=" optional ") >> cdn
    cdn >> n(6, "/static") >> s3
    ec2 >> n(7, "read secret") >> secrets
    secrets >> Edge(constraint="false", style="dotted") >> rds
    nat >> Edge(constraint="false", label=" patches / SSM ", style="dashed") >> ec2
    asg >> Edge(constraint="false", label=" replace dead ") >> ec2
    igw >> Edge(constraint="false", style="dotted") >> alb
