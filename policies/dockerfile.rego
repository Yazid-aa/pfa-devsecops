package dockerfile

import rego.v1

# Règle 1 : tag "latest" interdit
deny contains msg if {
	some i
	input[i].Cmd == "from"
	val := input[i].Value[0]
	endswith(val, ":latest")
	msg := sprintf("Image de base avec le tag 'latest' interdite : %s", [val])
}

# Règle 2 : tag explicite obligatoire
deny contains msg if {
	some i
	input[i].Cmd == "from"
	val := input[i].Value[0]
	not contains(val, ":")
	not contains(val, "@")
	msg := sprintf("Image de base sans tag explicite : %s", [val])
}

# Règle 3 : le conteneur ne doit pas tourner en root
has_non_root_user if {
	some i
	input[i].Cmd == "user"
	input[i].Value[0] != "root"
}

deny contains msg if {
	not has_non_root_user
	msg := "Aucune instruction USER non-root : le conteneur tournerait en root"
}
