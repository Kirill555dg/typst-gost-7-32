#import "../../lib.typ": *
#import "cover.typ": cover
#import "education.typ": compact
#import "assignment.typ": task
#show: mirea.study.with(title: cover, assignment: task, style: compact)
#contents()
#include "../atlas/body.typ"
#check-report(research: false)
