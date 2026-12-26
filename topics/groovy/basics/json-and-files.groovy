// Read and write files and JSON, both common in pipeline scripts.
import groovy.json.JsonOutput
import groovy.json.JsonSlurper

def file = File.createTempFile('release', '.json')
file.deleteOnExit()

file.text = JsonOutput.prettyPrint(JsonOutput.toJson([version: '1.4.0', services: ['api', 'web']]))
println file.text

def release = new JsonSlurper().parse(file)
println "version ${release.version} has ${release.services.size()} services"

def (major, minor, patch) = release.version.tokenize('.')*.toInteger()
println "next patch: ${major}.${minor}.${patch + 1}"
