REM PATRIOTA ADVENTURES
REM License: CC-BY.
REM Press Ctrl+R to run.

drv = driver()
print drv, ", detail type is: ", typeof(drv);

' Items
own_bullets = list()
alive_enemies = list()
leftShrapnels = list()
rightShrapnels = list()
bonuses = list()

' Stage
INTRO = 0
INSTRUCTION = 1
INGAME = 2
GAMEOVER = 3

' Screens
URSAL = 0
CUBA = 1
VENEZUELA = 2
CHINA = 3

'Stats
LIFES = 3
SPEED = 50
MAX_SPAWN = 6

' Enemys
LGBT_ENEMY = 0
MARX_ENEMY = 1

stage = INTRO
screen = URSAL

' RESOURCES

olavao = load_resource("olavao.quantized")
brasilolhochorando = load_resource("olho.quantized")

patriotrometro_0 = load_resource("patriotrometro0.quantized")
patriotrometro_1 = load_resource("patriotrometro1.quantized")
patriotrometro_2 = load_resource("patriotrometro2.quantized")
patriotrometro_3 = load_resource("patriotrometro3.quantized")

' Maps
fiesp_bg = load_resource("fiesp_bg.quantized")
inst_bg  = load_resource("inst_bg.quantized")

' Sprites
patriotaSprite = load_resource("patriota.sprite")
zapSprite = load_resource("zap.sprite")
bulletSprite = load_resource("bullet.sprite")

lgbtSprite = load_resource("lgbt.sprite")
'sfx 4096+1,860,0.2,1,380,0.01
' \say "harder better faster stonger" , 150, 70, 110, 90

REM next todo
REM - up, down, left,right e horizontais
REM esquema de fases
REM intro 
REM spawn de monstros

class point
    var x = 0
	var y = 0
endclass

def up(y, delta, speed)
	newY = y - delta * speed
	if newY < 0 then newY = 0
	return newY
enddef

def down(y, delta, speed)
	newY = y + delta * speed
	if newY >= 112 then newY = 111
	return newY
enddef

def moveRight(x, delta, speed)
	newX = x + delta * speed
	if newX > 150 then newX = 149
	return newX
enddef

def moveLeft(x, delta, speed)
	newX = x - delta * speed
	if newX < 0 then newX = 0
	return newX
enddef

class cBonus(point)
	def setPosition(xb, yb)
		x = xb
		y = yb
	enddef
endclass

class cEnemy(point)
	health = 0
	withDrop = true

	def setPosition(xe ,ye)
		x = xe
		y = ye
	enddef

	def setEnemyProperties(n)
		if n = LGBT_ENEMY then
			health = 1
			behavior = 0
		else if n = MARX_ENEMY
			health = 3
			behavior = 0
		endif
	enddef
endclass

def takeDamage(enemy, idx)
	enemy.health = enemy.health -1
	if enemy.health = 0 then
		remove(alive_enemies, idx)
		if enemy.withDrop = true then
			drop = new(cBonus)
			drop.setPosition(enemy.x, enemy.y)
			push(bonuses, drop)
		endif
	endif
enddef

def isTouched(a, b, size)
    x = a.x - b.x 
	y = a.y - b.y
	if abs(x) <= size and abs(y) <= size then
		return true
	else
		return false
	endif
enddef

class cBullet(point)
    def setPosition(xb, yb)
	  x = xb
	  y = yb
	enddef
	
	def checkIfIsTouched(shots, instbullet, idxBullet, instenemy, idxEnemy, size)
    	if isTouched(instbullet, instenemy, size) then
			takeDamage(instenemy, idxEnemy)
			remove(shots, idxBullet)
			return 1
		endif
		return 0
	enddef
endclass
bullet = new(cBullet)

class cShrapnel(cBullet)
	
endclass

class cPatriota(point)
    def setPosition(xp, yp)
	    x = xp
	    y = yp
	enddef
	
	life = 3
	bulletSpeed = 170
	bulletSpawn = 20
	niobioLvl = 0
	indestructableTime = 0
	x = 45
	y = 80

	def updatePosition(delta)
	    px = x
	    py = y
		' LEFT UP
		if btn(2) and btn(0) then
			px = moveLeft(x, delta, SPEED / 2)
			py = up(y, delta, SPEED / 2)
		' RIGHT UP
		elseif btn(1) and btn(2) then
			px = moveRight(x, delta, SPEED / 2)
			py = up(y, delta, SPEED / 2)
		' RIGHT DOWN
		elseif btn(1) and btn(3) then
			px = moveRight(x, delta, SPEED / 2)
			py = down(y, delta, SPEED / 2)
		' LEFT DOWN
		elseif btn(0) and btn(3) then
			px = moveLeft(x, delta, SPEED / 2)
			py = down(y, delta, SPEED / 2)
		' LEFT
		elseif btn(0) then
			px = moveLeft(x, delta, SPEED)
	    ' RIGHT
		elseif btn(1) then
			px = moveRight(x, delta, SPEED)
		' UP
		elseif btn(2) then
			py = up(y, delta, SPEED)
	    ' DOWN
		elseif btn(3) then
			py = down(y, delta, SPEED)
		endif

	setPosition(px, py)
	spr patriotaSprite, x, y
    enddef
	
	def decreaseHealth()
		life = life - 1
	enddef
	
	def resetHealth()
		life = 3
	enddef
	
	def powerUp()
		if niobioLvl < 3 then
			niobioLvl = niobioLvl + 1
		endif
	enddef

	def checkIfIsTouched(instbullet, patriota, size)
		if indestructableTime > 0 then
			indestructableTime = indestructableTime - 1
		elseif isTouched(instbullet, patriota, size) then
			patriota.decreaseHealth()
			print(patriota.life)
			indestructableTime = 60
		endif
	enddef
endclass

def debugMouse()
	touch 0, tx, ty, tb0
	text 30, 30, "MOUSE AT " + str(tx) + "," + str(ty), rgba(5, 255, 255)
enddef

def spawnNewBullet(origin)
	bullet = new(cBullet)
	bullet.setPosition(origin.x + 10, origin.y)
	push(own_bullets, bullet)
enddef

def spawnNewShrapnels(origin)
	leftShrapnel = new(cShrapnel)
	leftShrapnel.setPosition(origin.x + 9, origin.y - 2)
	push(leftShrapnels, leftShrapnel)
	
	rightShrapnel = new(cShrapnel)
	rightShrapnel.setPosition(origin.x + 14, origin.y - 2)
	push(rightShrapnels, rightShrapnel)
enddef

' Verifica se o tiro acertou algum inimigo (e remove os dois da tela)
def hitAnyEnemy(shots, shot, idxShot, size)
	hit = 0
	if len(alive_enemies) > 0 then
		for idxEnemy = len(alive_enemies) - 1 to 0 step -1
			instenemy = get(alive_enemies, idxEnemy)
			if shot.checkIfIsTouched(shots, shot, idxShot, instenemy, idxEnemy, size) = 1 then
				hit = 1
				exit
			endif
		next
	endif
	return hit
enddef

' Estilhacos: dir = -1 para a esquerda, 1 para a direita
def setShrapnels(shrapnels, delta, origin, dir)
	if len(shrapnels) > 0 then
		' de tras pra frente, porque remove da lista durante o laco
		for idxShrapnels = len(shrapnels) - 1 to 0 step -1
			instShrapnel = get(shrapnels, idxShrapnels)
			if hitAnyEnemy(shrapnels, instShrapnel, idxShrapnels, 5) = 0 then
				if instShrapnel.y = 0 then
					remove(shrapnels, idxShrapnels)
				else
					newY = up(instShrapnel.y, delta, origin.bulletSpeed)
					if dir < 0 then
						newX = moveLeft(instShrapnel.x, delta, origin.bulletSpeed / 8)
					else
						newX = moveRight(instShrapnel.x, delta, origin.bulletSpeed / 8)
					endif
					instShrapnel.setPosition(newX, newY)
					line newX, newY, newX + dir, newY - 1, 1
				endif
			endif
		next
	endif
enddef

b = 0
def setBullets(delta, origin)
	setShrapnels(leftShrapnels, delta, origin, -1)
	setShrapnels(rightShrapnels, delta, origin, 1)

	' Set bullets position
	if len(own_bullets) > 0 then
		for idxBullet = len(own_bullets) - 1 to 0 step -1
			instbullet = get(own_bullets, idxBullet)
			newY = up(instbullet.y, delta, origin.bulletSpeed)
			instbullet.setPosition(instbullet.x, newY)
			spr bulletSprite, instbullet.x, instbullet.y

			' Remove bullets that hit an enemy or are on top
			if hitAnyEnemy(own_bullets, instbullet, idxBullet, 10) = 0 then
				if instbullet.y = 0 then
					remove(own_bullets, idxBullet)
				endif
			endif
		next
	endif

	' b = ticks contados para o spawn de outra bala
	b = b + 1
    if b >= origin.bulletSpawn then
		spawnNewBullet(origin)
		if origin.niobioLvl >= 3 then
			spawnNewShrapnels(origin)
		endif
		b = 0
	endif
enddef

def setEnemies(delta, patriota)
	for e in alive_enemies
		e.y = e.y + delta * 6
		if e.y > 100 then
			e.y = 20
		endif
		spr lgbtSprite, e.x, e.y
	next
	for bonusInst in bonuses
		spr zapSprite, bonusInst.x, bonusInst.y + 20
	next
enddef

' Um inimigo a cada 10 ticks, ate completar a onda
spawned = 0
spawnTick = 0
def spawnWave()
	if spawned < MAX_SPAWN then
		if spawnTick mod 10 = 0 then
			enemy = new(cEnemy)
			enemy.setPosition(20 + spawned * 20, 20)
			enemy.setEnemyProperties(LGBT_ENEMY)
			push(alive_enemies, enemy)
			spawned = spawned + 1
		endif
		spawnTick = spawnTick + 1
	endif
enddef

def levelName(n)
	text 4, 4, n, rgba(149, 255, 119, 200)
enddef

patriota = new(cPatriota)

iNiobioWarning = 0
def setPatriota(delta, patriota)
	patriota.updatePosition(delta)
	
	if len(alive_enemies) > 0 then
		for enemyIdx = 0 to len(alive_enemies) - 1
			enemyInst = get(alive_enemies, enemyIdx)
			patriota.checkIfIsTouched(enemyInst, patriota, 4)
		 next
	endif
	
	if len(bonuses) > 0 then
		for bonusIdx = len(bonuses) - 1 to 0 step -1
			bonusInst = get(bonuses, bonusIdx)
			if isTouched(patriota, bonusInst, 8) then
				patriota.powerUp()
				remove(bonuses, bonusIdx)
			endif
		next
	endif

	if patriota.niobioLvl = 0 then
		patriota.bulletSpeed = 100
		patriota.bulletSpawn = 20
		img patriotrometro_0, 2, 105
	elseif patriota.niobioLvl = 1 then
		patriota.bulletSpeed = 200
		patriota.bulletSpawn = 10
		img patriotrometro_1, 2, 105
	elseif patriota.niobioLvl = 2 then
		patriota.bulletSpeed = 300
		patriota.bulletSpawn = 8
		img patriotrometro_2, 2, 105
	elseif patriota.niobioLvl = 3 then
		patriota.bulletSpeed = 310
		patriota.bulletSpawn = MAX_SPAWN
		img patriotrometro_3, 2, 105
		iNiobioWarning = iNiobioWarning + 1
		if iNiobioWarning > 0 and iNiobioWarning < 10 then
			text 20, 105, "Seu niobio esta", rgba(226, 106, 106)
			text 14, 115, "no maximo poder!!!", rgba(226, 106, 106)
		elseif iNiobioWarning >= 10 then
			iNiobioWarning = 0
		endif
	endif

	return patriota
enddef

t = 0
REM play "T120 B6 E6 D#6 E6 F#6 G#3 F#6 G#6 A6 A#6 B3", 0, 0, true

def game(delta)
	if screen = URSAL then
		img fiesp_bg, 0, 0
		levelName("FASE 1 - FIESP")
	elseif screen = CUBA then
		img fiesp_bg, 0, 0
		levelName("FASE 2 - CUBA")
	elseif screen = VENEZUELA then
		img fiesp_bg, 0, 0
		levelName("FASE 3 - VENEZUELA")
	elseif screen = CHINA then
		img fiesp_bg, 0, 0
		levelName("FASE 4 - CHINA")
	endif

	patriota = setPatriota(delta, patriota)
	setBullets(delta, patriota)
	setEnemies(delta, patriota)

	' acabou a onda: passa de fase (ou repete a ultima)
	if spawned = MAX_SPAWN and len(alive_enemies) = 0 then
		if screen < CHINA then
			screen = screen + 1
		endif
		spawned = 0
		spawnTick = 0
	endif
	spawnWave()

	if patriota.life < 1 then
		stage = GAMEOVER
	endif
enddef

t = 0
def title(delta)
	if t > 1 then
		if t mod 3 = 0 then
			text 5, 10, "PATRIOTA ADVENTURES" rgba(50, 205, 50, 127)
		elseif t mod 3 = 1 then
			text 5, 10, "PATRIOTA ADVENTURES" rgba(0, 191, 255, 127)
		elseif t mod 3 = 2 then
			text 5, 10, "PATRIOTA ADVENTURES" rgba(0, 0, 205, 127)
		endif
	endif
	
	if t = 30 then
		stage = INGAME
	   ' stage = INSTRUCTION
	endif
	t = t + 1
enddef

tgo = 0
def gameovers(delta)
	img inst_bg, 0, 0
	text 45, 30, "GAME OVER" rgba(105, 105, 105,207)
	img brasilolhochorando, 35,50
	
	if tgo > 100 then
		patriota.life = 3
		tgo = 0
		stage = INGAME
	endif
	tgo = tgo + 1
enddef

ti = 0
def instructions(delta)
	img inst_bg, 0, 0
	img olavao, 50, 50
	text 55, 105, "Olavo" rgba(105, 105, 105, 127)
	if ti > 1 then
		if ti <= 150 then
			text 10, 10, " O Brasil precisa" rgba(105, 105, 105, 207)
			text 5, 20, "    de voce!!!" rgba(105, 105, 105, 207)
		elseif ti <= 250 then
			text 5, 10, "Estamos sendo" rgba(105, 105, 105, 207)
			text 10, 20, " ameacados pelo" rgba(105, 105, 105, 207)
		    text 10, 30, " comunismo!!1!!" rgba(105, 105, 105, 207)
		elseif ti <= 350 then
			text 5, 10, "E a globo" rgba(105, 105, 105, 207)
			text 5, 20, "  so mente!!" rgba(105, 105, 105, 207)
		elseif ti <= 450 then
			text 3, 10, "Somente o verdadeiro" rgba(105, 105, 105, 207)
			text 3, 20, "patriota pode trazer" rgba(105, 105, 105, 207)
			text 3, 30, "a ordem e progresso" rgba(105, 105, 105, 207)
		elseif ti <= 550 then
			text 5, 10, "ACABE COM OS" rgba(105, 105, 105, 207)
			text 5, 20, "VERMELHOS DA URSAL!!" rgba(105, 105, 105, 207)
		elseif ti <= 680 then
			stage = INGAME
		endif
	endif
	ti = ti + 1
enddef

update_with(drv, lambda(delta)(
	if stage = INTRO then
		title(delta)
	elseif stage = INSTRUCTION then
		instructions(delta)
	elseif stage = INGAME then
		game(delta)
	elseif stage = GAMEOVER then
		gameovers(delta)
	endif
))