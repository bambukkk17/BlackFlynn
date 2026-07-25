from dataclasses import dataclass, field


@dataclass
class Asset:

    target: str

    hostname: str = ""

    os: str = ""

    status: str = "Discovered"

    ports: list = field(default_factory=list)

    services: list = field(default_factory=list)

    highest_risk: str = "LOW"