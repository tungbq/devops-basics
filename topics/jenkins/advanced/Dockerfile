FROM jenkins/jenkins:lts-jdk21

# Plugins are installed into the image, so every container starts the same way
RUN jenkins-plugin-cli --plugins configuration-as-code job-dsl workflow-aggregator pipeline-stage-view

# No setup wizard: everything comes from casc.yaml
ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"
ENV CASC_JENKINS_CONFIG=/var/jenkins_config/casc.yaml
