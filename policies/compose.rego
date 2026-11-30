package compose

import rego.v1

# Règle 4 : conteneur privilégié interdit
deny contains msg if {
	some name, svc in input.services
	svc.privileged == true
	msg := sprintf("Service '%s' : mode privileged interdit", [name])
}

# Règle 5 : réseau host interdit
deny contains msg if {
	some name, svc in input.services
	svc.network_mode == "host"
	msg := sprintf("Service '%s' : network_mode host interdit", [name])
}
