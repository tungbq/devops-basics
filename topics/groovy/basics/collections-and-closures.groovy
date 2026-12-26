// Closures, lists and maps: most of what a Jenkinsfile or shared library needs.

// A closure is a block of code you can store and pass around. "it" is its default argument.
def shout = { it.toUpperCase() }
assert shout('deploy') == 'DEPLOY'

def services = ['api', 'web', 'worker']
println services.collect(shout)
println services.findAll { it.startsWith('w') }
services.eachWithIndex { name, i -> println "${i + 1}. ${name}" }

def replicas = [api: 3, web: 2, worker: 1]
replicas.each { name, count -> println "${name} runs ${count} replica(s)" }
println "total replicas: ${replicas.values().sum()}"

// Safe navigation and a default value instead of a NullPointerException
def owner = null
println "owner: ${owner?.name ?: 'nobody'}"
