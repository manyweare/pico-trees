--trees

tree_num = 1
start_x = 64
start_y = 64
root_num = 3
max_nodes = 200
max_gen = 6
min_spd = 1
max_spd = 2
min_branches = 2
max_branches = 2
min_r = 1
max_r = 4
length = 14
clrs = { 1, 1, 2, 8 }

function init_trees()
	trees = {}
	for i = 1, tree_num do
		local tree = new_tree(start_x, start_y)
		add(trees, tree)
	end
end

function new_node(x, y, l, gen)
	local n = {
		x = x,
		y = y,
		sx = x,
		sy = y,
		spd = rndf(min_spd, max_spd),
		gen = gen,
		mature = false,
		dying = false,
		r = 1
	}
	--flower
	if n.spd < max_spd * .85 then
		n.fc, n.fr = 2, 1
	else
		n.fc, n.fr = 8, rndi(min_r, max_r)
	end
	--target position
	local r = rand_in_circle(x, y, l)
	n.tx, n.ty = r.x, r.y
	return n
end

function new_tree(x, y)
	local tree = {}
	local n = new_node(x, y, rndi(length * .5, length * 2), 1)
	add(tree, n)
	return tree
end

function update_nodes(tree)
	for n in all(tree) do
		if not n.mature then
			local dist = flr(approx_dist(n.x, n.y, n.tx, n.ty))
			if dist == 0 then
				if n.dying then
					del(tree, n)
				else
					n.mature = true
					n.x, n.y = n.tx, n.ty
					--generate more branches if the generation limit hasn't been reached
					if (n.gen < max_gen) generate_branch(tree, n)
				end
			else
				local dir = atan2(n.tx - n.x, n.ty - n.y)
				n.x = n.x + cos(dir) * n.spd
				n.y = n.y + sin(dir) * n.spd
			end
		end
	end
end

function update_trees()
	for tree in all(trees) do
		update_nodes(tree)
	end
end

function draw_trees()
	for tree in all(trees) do
		for i = 0, #tree do
			local n = tree[i + 1]
			if n != nil then
				local c = clrs[max(1, flr((n.gen / max_gen) * #clrs))]
				line(n.sx, n.sy, n.x, n.y, c)
			end
		end
		for i = 0, #tree do
			local n = tree[i + 1]
			if n != nil then
				--grow "flower"
				if n.mature and n.gen == max_gen then
					if n.r < n.fr then
						n.r += .05
					end
					--breathing
					if n.fr >= 2 then
						n.r = mid(n.fr * .7, n.r + sin(t() / 3), n.fr * 1.1)
					end
					circfill(n.x, n.y, n.r, n.fc)
				end
			end
		end
	end
end

function generate_branch(tree, n)
	local r = rndi(min_branches, max_branches)
	for i = 1, r do
		--skip if reached the max nodes for the simulation
		if #tree < max_nodes then
			local new_n = new_node(n.x, n.y, max(3, length - n.gen), n.gen + 1)
			add(tree, new_n)
		end
	end
end

function kill_node(tree, n)
	n.dying = true
	n.mature = false
	n.tx, n.ty = n.sx, n.sy
end

function kill_tree(tree)
	for n in all(tree) do
		kill_node(tree, n)
	end
end

function kill_flower_or_tree(tree)
	local flower
	for n in all(tree) do
		if not n.dying and n.r >= 2 then
			flower = n
			kill_node(tree, n)
			return
		end
	end
	if (not flower) kill_tree(tree)
end

------------------------------------------

function _init()
	frame = 0
	init_trees()
end

function _update()
	if (btnp(4)) init_trees()
	if (btnp(5)) kill_flower_or_tree(trees[1])
	--
	frame += 1
	update_trees()
end

function _draw()
	cls()
	print("press z to respawn tree", 5)
	print("press x to kill flower (or tree)", 5)
	draw_trees()
end