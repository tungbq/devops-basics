import jenkins.model.Jenkins
import jenkins.model.JenkinsLocationConfiguration

def jenkins = Jenkins.get()
jenkins.numExecutors = 2
jenkins.labelString = "linux docker"
jenkins.save()
JenkinsLocationConfiguration.get().url = "http://localhost:18110/"

// Someone pressed "Build Now"
Thread.start {
  while (jenkins.initLevel != hudson.init.InitMilestone.COMPLETED) { sleep(500) }
  jenkins.getItem("deploy-shop").scheduleBuild2(0)
}
