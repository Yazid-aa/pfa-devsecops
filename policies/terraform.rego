package terraform

import rego.v1

# Règle 6 : conteneur privilégié interdit
deny contains msg if {
	some rc in input.resource_changes
	rc.type == "docker_container"
	rc.change.after.privileged == true
	msg := sprintf("Ressource '%s' : mode privileged interdit", [rc.address])
}

# Règle 7 : port SSH (22) exposé interdit
deny contains msg if {
	some rc in input.resource_changes
	rc.type == "docker_container"
	some p in rc.change.after.ports
	p.internal == 22
	msg := sprintf("Ressource '%s' : exposition du port SSH (22) interdite", [rc.address])
}
