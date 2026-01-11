module cron

import time

fn test_parse() {
	println(parse("*/15 * 1-4 * *") or {panic(err)})
}

fn test_job() {
	mut job := Job {
		expr: "0 0 8 * * *"
		name: "test"
		run: fn () int {
			t := time.now()
			println("${t} run")
			return 0
		}
	}
	job.start() or {panic(err)}
}