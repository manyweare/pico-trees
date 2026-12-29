--utils

--int rnd
function rndi(n, x)
	return flr(rnd(x + 1 - n)) + n
end

--float rnd
function rndf(n, x)
	return rnd(x - n + 0x.0001) + n
end

function rand_in_circle(x, y, r)
	local theta = rndf(0, 1)
	local rx = x + r * cos(theta)
	local ry = y + r * sin(theta)
	return { x = rx, y = ry }
end

--adapted from @musurca (https://www.lexaloffle.com/bbs/?tid=36059)
function approx_dist(ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	dx, dy = dx ^^ (dx >> 31), dy ^^ (dy >> 31)
	return dist_trig(dx, dy)
end

--adapted from @pancelor (https://www.lexaloffle.com/bbs/?pid=168322#p)
function dist_trig(dx, dy)
	local a = atan2(dx, dy)
	return dx * cos(a) + dy * sin(a)
end