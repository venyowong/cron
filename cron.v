module cron

import time
import venyowong.log

#flag -I@VMODROOT
#flag @VMODROOT/ccronexpr.c
#include "ccronexpr.h"

const expr_years_length = 29

@[typedef]
pub struct C.cron_expr {
pub mut:
    seconds        [8]u8
    minutes        [8]u8
    hours          [3]u8
    days_of_week   [1]u8
    days_of_month  [4]u8
    months         [2]u8
    day_in_month   [1]i8
    flags          [1]u8
    years          [expr_years_length]u8
}

pub type CronExpr = C.cron_expr

fn C.cron_parse_expr(expression &char, target &CronExpr, error &&char)

fn C.cron_next(expr &CronExpr, date i64) i64

fn C.cron_prev(expr &CronExpr, date i64) i64

pub struct Job {
mut:
    cron_expr CronExpr
pub:
    expr string
    name string
    run fn () int @[required]
}

pub fn parse(expr string) !CronExpr {
	mut e := CronExpr{}
	mut err := "".str
	C.cron_parse_expr(expr.str, &e, &err)
	if err != unsafe{nil} {
		return error(unsafe{cstring_to_vstring(err)})
	}

	return e
}

pub fn (mut job Job) start() ! {
    job.cron_expr = parse(job.expr)!

    for {
        job.run()

        current := time.now().local_unix()
        next := C.cron_next(&job.cron_expr, current)
        t := time.unix(next)
        log.info("${job.name} task completion, next execution time: ${t}")
        time.sleep((next - current) * time.second)
    }
}