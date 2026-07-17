# 1. Isolated Virtual Private Cloud (VPC)
resource "google_compute_network" "gke_vpc" {
  name                    = "secure-gke-vpc"
  auto_create_subnetworks = false
}

# 2. Hardened Subnetwork for GKE Nodes
resource "google_compute_subnetwork" "gke_subnet" {
  name                     = "secure-gke-subnet"
  ip_cidr_range            = "10.10.0.0/24"
  region                   = var.gcp_region
  network                  = google_compute_network.gke_vpc.id
  private_ip_google_access = true # Crucial requirement to resolve GCP APIs via Workload Identity

  # Secondary ranges dedicated exclusively to dynamic Pod and Service routing
  secondary_ip_range {
    range_name    = "k8s-pod-range"
    ip_cidr_range = "10.100.0.0/16"
  }
  secondary_ip_range {
    range_name    = "k8s-service-range"
    ip_cidr_range = "10.200.0.0/20"
  }
}

# 3. Cloud Router (Required backend configuration for Cloud NAT)
resource "google_compute_router" "nat_router" {
  name    = "gke-nat-router"
  region  = var.gcp_region
  network = google_compute_network.gke_vpc.id
}

# 4. Cloud NAT Gatekeeper (Provides private nodes secure outbound capability with no inbound public access)
resource "google_compute_router_nat" "gke_nat" {
  name                               = "secure-gke-nat"
  router                             = google_compute_router.nat_router.name
  region                             = var.gcp_region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.gke_subnet.id
    source_ip_ranges_to_nat = ["PRIMARY_IP_RANGE", "LIST_OF_SECONDARY_IP_RANGES"]
    secondary_ip_range_names = ["k8s-pod-range"]
  }
}
