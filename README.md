# Certified Kubernetes Administrator (CKA) Course

This repository holds extra material for the [Certified Kubernetes Administrator (CKA)](https://app.kodekloud.com/learn/course/cka-certification-course-certified-kubernetes-administrator/overview) course on KodeKloud. None of it is required for the certification exam.

## Reporting problems

* **The course, including its labs and mock exams:** please report these on our [Discord server](https://discord.gg/VAfhT6ZR9E). Don't raise them as issues in this repository.
* **The labs in this repository**, such as the cluster builds listed under [Contents](#contents): please [raise a GitHub issue](https://github.com/kodekloudhub/certified-kubernetes-administrator-course/issues).

## Course notes

The course notes are now kept on our Notes site:

👉 [Certified Kubernetes Administrator (CKA) notes](https://notes.kodekloud.com/docs/Certified-Kubernetes-Administrator-CKA)

The notes that used to be in this repository have been removed. Use the Notes site for the current version.

## Exam practice

When you have finished the course, test yourself with the [Ultimate Certified Kubernetes Administrator (CKA) Mock Exam Series](https://app.kodekloud.com/learn/course/ultimate-certified-kubernetes-administrator-cka-mock-exam/overview). This is a separate course. It is included in a KodeKloud subscription, but not if you bought the CKA course on Udemy.

For help with some of the harder questions, see [Ultimate Mocks](docs/01-Ultimate-Mocks/) in this repository.

## Before you start

There are no prerequisites for the CKA exam, but some Linux knowledge is advisable. You will work at the command line throughout the course and the exam. If you're not comfortable with that, take our [Linux Basics](https://app.kodekloud.com/learn/course/the-linux-basics-course/overview) course first.

## About the exam

As stated by the Linux Foundation when this page was last updated (December 2026):

* It is an online, proctored, performance-based exam. You solve multiple tasks at a command line running Kubernetes.
* You have 2 hours.
* You need 66% or more to pass.
* The exam includes one retake and two attempts on the exam simulator. The simulator is not included in SINGLE exam registrations.
* The certification is valid for 2 years. You have 12 months to schedule and take the exam.

These details change. Always check the Linux Foundation's [CKA page](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/) and [FAQ](https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks) for the current rules.

## Contents

- [01-Ultimate-Mocks](docs/01-Ultimate-Mocks/)

- [02-Tips-and-Tricks](docs/02-tips-and-tricks/)
  - [01-Server for testing network policies](docs/02-tips-and-tricks/docs/01-server-for-testing-network-policies.md)
  - [02-Client-for-testing-network-things](docs/02-tips-and-tricks/docs/02-client--for-testing-network-things.md)

- 03-Cluster-Builds
  - [Various kubeadm cluster configurations](./kubeadm-clusters) - Including for Apple Silicon!
  - [Installing Managed Clusters in Cloud Playgrounds](./managed-clusters/)
