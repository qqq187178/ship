enemyVoApi={
	enemyAll={},
	flag=-1,
}

function enemyVoApi:clear()
    if self.enemyAll~=nil then
        for k,v in pairs(self.enemyAll) do
            self.enemyAll[k]=nil
        end
        self.enemyAll=nil
    end
    self.enemyAll={}
	self.flag=-1
end
function enemyVoApi:getFlag()
	return self.flag
end
function enemyVoApi:setFlag(flag)
	self.flag=flag
end
function enemyVoApi:formatData(data)
    if data~=nil then
		local beforeNum=self:getEnemyNum()
		self:clear()
        require "luascript/script/game/gamemodel/enemy/enemyVo"
        for k,v in pairs(data) do
			if v.ts>base.serverTime then
	            local evo = enemyVo:new()
	            evo:initWithData(tonumber(v.islandType),tonumber(v.level),v.place,v.ts,v.attackerName,v.isdeadfight)
	            table.insert(self.enemyAll,evo)
			end
        end
        local function sortAsc(a, b)
            return a.time < b.time
        end
        table.sort(self.enemyAll,sortAsc)
		local afterNum=self:getEnemyNum()
		if beforeNum~=afterNum then
			self.flag=0
		end
    end
end
function enemyVoApi:hasEnemy()
	local num=self:getEnemyNum()
	if num>0 then
		return true
	else
		return false
	end
end
function enemyVoApi:getEnemyNum()
	local enemyAll=self:getEnemyAll()
	local num=0
	if enemyAll~=nil then
		num=SizeOfTable(enemyAll)
	end
	return num
end
function enemyVoApi:getEnemyAll()
	if self.enemyAll==nil then
		self.enemyAll={}
	end
	return self.enemyAll
end

function enemyVoApi:enemyArrive()
	local isArrive=-1
	local attackerName=""
	local enemyAll=self:getEnemyAll()
	if enemyAll~=nil and SizeOfTable(enemyAll)>0 then
		isArrive=enemyAll[1].time-base.serverTime
		attackerName=enemyAll[1].attackerName
		if isArrive<0 then
			isArrive=0
		end
	end
	return isArrive,attackerName
end

function enemyVoApi:deleteEnemy(x,y)
	local enemyAll=self:getEnemyAll()
	for k,v in pairs(enemyAll) do
		if v.place[1]==x and v.place[2]==y then
			table.remove(self.enemyAll,k)
			self.flag=0
		end
	end
end
