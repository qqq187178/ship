
heroVoApi={
	heroList={},
	soulList={},
	info={},
	troopsTb={0,0,0,0,0,0},
	defTroops={0,0,0,0,0,0},
	arenaTroops={0,0,0,0,0,0},
	allianceTroops={0,0,0,0,0,0},
	stats={d={},m={},a={},l={},z={}},--各种队列状态
	serverWarTroop1={0,0,0,0,0,0}, --跨服个人战英雄第一场
    serverWarTroop2={0,0,0,0,0,0}, --跨服个人战英雄第二场
    serverWarTroop3={0,0,0,0,0,0}, --跨服个人战英雄第三场
    serverWarTeamTroops={0,0,0,0,0,0}, --跨服军团战英雄
    serverWarTeamCurTroops={0,0,0,0,0,0}, --跨服军团战当前英雄
    bossbattleTroops={0,0,0,0,0,0},--世界boss
    localWarTroops={0,0,0,0,0,0}, --区域战英雄
    localWarCurTroops={0,0,0,0,0,0}, --区域战当前英雄
    storyTroops={0,0,0,0,0,0}, --关卡英雄
    allianceWar2Troops={0,0,0,0,0,0}, --新军团战英雄
    allianceWar2CurTroops={0,0,0,0,0,0}, --新军团战当前英雄
    currentHonorID=nil,					--当前正在进行授勋任务的英雄ID
    realiseSkillList={}, 	--领悟出来的技能列表，{h1={s101=10,s102=15},h2={...}}
    dimensionalWarTroops={0,0,0,0,0,0}, --异元战场报名英雄
    dimensionalWarTroopsData={0,0,0,0,0,0}, --异元战场报名英雄数据，hid-品阶-等级
    worldWarTroop1={0,0,0,0,0,0}, --世界争霸英雄部队一
    worldWarTroop2={0,0,0,0,0,0}, --世界争霸英雄部队二
    worldWarTroop3={0,0,0,0,0,0}, --世界争霸英雄部队三

    alienWeaponTroop1 = {0,0,0,0,0,0}, -- 异星武器护航任务部队1
    alienWeaponTroop2 = {0,0,0,0,0,0}, -- 异星武器护航任务部队2
    alienWeaponTroop3 = {0,0,0,0,0,0}, -- 异星武器护航任务部队3
    alienWeaponRobTroop = {0,0,0,0,0,0}, -- 异星武器掠夺部队
    alienWeaponExploreTroop = {0,0,0,0,0,0}, -- 异星武器探索部队

    serverWarLocalTroop1={0,0,0,0,0,0}, --群雄争霸英雄部队一
    serverWarLocalTroop2={0,0,0,0,0,0}, --群雄争霸英雄部队二
    serverWarLocalTroop3={0,0,0,0,0,0}, --群雄争霸英雄部队三
    serverWarLocalCurTroop1={0,0,0,0,0,0}, --群雄争霸英雄部队现状一
    serverWarLocalCurTroop2={0,0,0,0,0,0}, --群雄争霸英雄部队现状二
    serverWarLocalCurTroop3={0,0,0,0,0,0}, --群雄争霸英雄部队现状三

    oceanExpeditionHeros={0,0,0,0,0,0}, -- 远洋出征
    medalHeros={0,0,0,0,0,0},--徽章副本
    acMedalTroops={0,0,0,0,0,0},--徽章活动副本
    ac4thHeros={0,0,0,0,0,0},--4周年

    greatRouteHeros={0,0,0,0,0,0}, -- 伟大航线

    exp=0, -- 三种经验书转成的经验值
    championshipWarPersonalHeroTb={0,0,0,0,0,0}, --军团锦标赛个人战将领
    championshipWarHeroTb={0,0,0,0,0,0}, --军团锦标赛军团战将领
    playChallengeHeroTb={0,0,0,0,0,0},--47关卡扫荡部队
    playEliteHeroTb={0,0,0,0,0,0},--48剧情战役扫荡部队
    playExploreHeroTb={0,0,0,0,0,0},--49装备探索扫荡部队
    playMedalHeroTb={0,0,0,0,0,0},--50徽章副本扫荡部队
    warDirectHeroTb={0,0,0,0,0,0},--53 战争指挥部
    unionDrillDenfenseHero= {0,0,0,0,0,0}, --54 联合军演 将领
    peakArenaDefenseHero={0,0,0,0,0,0}, --55 巅峰竞技场 防守将领
    peakArenaAttackHero={0,0,0,0,0,0}, --56 巅峰竞技场 进攻将领
    otherHeroTroops={},

    platWarTroop1={0,0,0,0,0,0}, --平台战英雄部队一
    platWarTroop2={0,0,0,0,0,0}, --平台战英雄部队二
    platWarTroop3={0,0,0,0,0,0}, --平台战英雄部队三

	defenceEnemyTroop1={0,0,0,0,0,0},-- 抵抗叛军英雄部队一
	defenceEnemyTroop2={0,0,0,0,0,0},-- 抵抗叛军英雄部队二
	defenceEnemyTroop3={0,0,0,0,0,0},-- 抵抗叛军英雄部队三
	defenceEnemyTroop4={0,0,0,0,0,0},-- 协战别人的部队

	heroListForDisplay={}, -- 别人的将领数据，用于展示将领的多元化数据

	iconBgColorList={"iconBg_gray_150.png","iconBg_green_150.png","iconBg_blue_150.png","iconBg_purple_150.png","iconBg_orange_150.png","iconBg_red_150.png",}, -- 将领头像背景图配置

	needRepairSkill = true,
}
function heroVoApi:clear()

	heroAdjutantVoApi:clear()

    self.heroList={}
    self.soulList={}
    self.info={}
    self.currentHonorID=nil
    self.realiseSkillList={}
    self.troopsTb={0,0,0,0,0,0}
    self.defTroops={0,0,0,0,0,0}
	self.arenaTroops={0,0,0,0,0,0}
    self.stats={d={},m={},a={},l={},z={}}
    self:clearServerWarTroops()
    self:clearServerWarTeamTroops()
    self:clearServerWarTeamCurTroops()
    self.bossbattleTroops={0,0,0,0,0,0}
    self.storyTroops={0,0,0,0,0,0}
    self:clearLocalWarTroops()
    self:clearLocalWarCurTroops()
    self:clearAllianceWar2Troops()
    self:clearAllianceWar2CurTroops()
    self:clearDimensionalWarTroops()
    self:clearWorldWarTroops()
    self:clearAlienWeaponTroops()
    self:clearAlienWeaponRobTroops()
    self:clearAlienWeaponExploreTroops()
    self:clearServerWarLocalTroops()
    self:clearServerWarLocalCurTroops()
    self:clearOceanExpeditionHeros()
    self:clearMedalHeros()
    self:clearGreatRouteHeros()
    self:clearChampionshipWarHeroTb()
    self:clearChampionshipWarPersonalHeroTb()
    self:clearPeakArenaDefenseHeros()
    self:clearPeakArenaAttackHeros()
    self.exp=0
    self.playChallengeHeroTb={0,0,0,0,0,0}--47关卡扫荡部队
    self.playEliteHeroTb={0,0,0,0,0,0}--48剧情战役扫荡部队
    self.playExploreHeroTb={0,0,0,0,0,0}--49装备探索扫荡部队
    self.playMedalHeroTb={0,0,0,0,0,0}
    self:clearWarDirectHeros() --53 战争指挥部

    self:clearUnionDrillHeros() --54 联合军演
    self.otherHeroTroops={}
    self:clearPlatWarTroops()

	self:clearDefenceEnemyTroops() -- 抵抗叛军
	self.heroListForDisplay = {}

	self.needRepairSkill = true
end



function heroVoApi:allAtkHero()
	local tb = {}
	if self.stats.a~=nil then
		for k,v in pairs(self.stats.a) do
			for i,j in pairs(v) do
				table.insert(tb,j)
			end
		end
	end
	if self.stats.l~=nil then
		for k,v in pairs(self.stats.l) do
			for i,j in pairs(v) do
				table.insert(tb,j)
			end
		end
	end
	return tb
end

--根据队列id获得当前队列对应的将领
function heroVoApi:getHeroTbBySlotId(slotId)
	local tb = {}
	if slotId and self.stats and self.stats.a~=nil then
		for k,v in pairs(self.stats.a) do
			if tonumber(RemoveFirstChar(k)) == slotId then
				for i,j in pairs(v) do
					table.insert(tb,j)
				end
			end
		end
	end
	return tb
end

function heroVoApi:defAtkHero()
	local tb = {}
	for k,v in pairs(self:allAtkHero()) do
		for i,j in pairs(self:getDefHeroList()) do
			if v==j then
				table.insert(tb,j)
			end
		end
	end
	return tb
end

function heroVoApi:getHeroColor(productOrder)
	local color = G_attributeColor
	if productOrder==2 then
		color=G_PropertyColor18
	elseif productOrder==3 then
		color=G_PropertyColor19
	elseif productOrder==4 then
		color=G_PropertyColor20
	elseif productOrder==5 then
		color=G_PropertyColor21
	elseif productOrder==6 then
		color=G_PropertyColor22
	end
	return color
end

function heroVoApi:isHaveHero()
	local isHave = false

	if SizeOfTable(self.heroList)>0 then
		isHave = true
	end

	return isHave
end

function heroVoApi:setDefHeroList(tb)
	if tb~=nil then
		if self.stats.d==nil then
			self.stats.d={}
			self.stats.d[1]={}
		end
		self.stats.d[1]=tb
		self.defTroops=tb
	end
end

function heroVoApi:getDefHeroList()
	if self.stats.d~=nil and SizeOfTable(self.stats.d)>0 then
		self.defTroops=self.stats.d[1]
	end
	return self.defTroops
end

function heroVoApi:getArenaHeroList()
	if self.stats.m~=nil and SizeOfTable(self.stats.m)>0 then
		self.arenaTroops=self.stats.m[1]
	end
	return self.arenaTroops
end

function heroVoApi:setArenaHeroList(tb)
	if tb==nil then
		tb={0,0,0,0,0,0}
	end
	if self.stats.m==nil then
		self.stats.m={}
		self.stats.m[1]={}
	end
	self.stats.m[1]=tb
	self.arenaTroops=tb
end


function heroVoApi:getBossHeroList()
	return self.bossbattleTroops
end

function heroVoApi:setBossHeroList(tb)
	if tb==nil then
		tb={0,0,0,0,0,0}
	end
	self.bossbattleTroops=tb
end

function heroVoApi:setAllianceHeroList(tb)
	if tb~=nil and SizeOfTable(tb)>0 then
		self.allianceTroops=tb
	else
		local isSaved,tankTb,heroTb = G_getAllianceWarFormation()
		if heroTb~=nil and SizeOfTable(heroTb)>0 then
			self.allianceTroops=heroTb
		end
	end
end

function heroVoApi:setAllianceHeroByIndex(pos,hid)
	if pos and self.allianceTroops then
		self.allianceTroops[pos]=hid
	end
end

function heroVoApi:getAllianceHeroList()
	return self.allianceTroops
end

function heroVoApi:getMachiningHeroList(tb)
	for k,v in pairs(self.troopsTb) do
		if SizeOfTable(tb[k])==0 then
			self:setTroopsByPos(k,0)
		end
	end
	return self.troopsTb
end

function heroVoApi:isHaveTroops()
	local ishave=false
	for k,v in pairs(self.troopsTb) do
		if v~=0 then
			ishave=true
		end
	end
	return ishave
end

function heroVoApi:bestHero(type,tankTb)
	local tempTanks
	if tankTb then
		tempTanks=tankTb
	else
		tempTanks=tankVoApi:getTanksTbByType(type)
	end

	local heroList=G_clone(self.heroList)
	-- table.sort(heroList,function(a,b) return a.heroPower>b.heroPower end)
	-- local tb = {}
	-- local index=nil
	if type then
		if type==7 or type==8 or type==9 then
			heroList=self:getCanSetBestHeroList(heroList,type-6)
		end 
		if type==13 or type==14 or type==15 then
			heroList=self:getWorldWarCanSetBestHeroList(heroList,type-12)
		end
		if type==11 then
			heroList=self:getBestHeroListExpedition()
			-- table.sort(heroList,function(a,b) return a.heroPower>b.heroPower end)
		end
		if type==24 or type==25 or type==26 then
			heroList=self:getServerWarLocalCanSetBestHeroList(heroList,type-23)
		end 
		if type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
			heroList=self:getPlatWarCanSetBestHeroList()
		end
		if type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
			heroList=self:getDefenceEnemyCanSetBestHeroList(heroList,type-(G_troopType_defenceEnemy_troop1 - 1))
		end
		if type==G_FIGHT_TYPE_rewourceWar1 or type==G_FIGHT_TYPE_rewourceWar2 or type==G_FIGHT_TYPE_rewourceWar3 then
			heroList=self:getResWarCanSetBestHeroList()
		end
		if type==G_FIGHT_TYPE_crossDrill1 or type==G_FIGHT_TYPE_crossDrill2 or type==G_FIGHT_TYPE_crossDrill3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_crossDrill1,3)
		end
		if type==G_FIGHT_TYPE_tradeWar_pTrade1 or type==G_FIGHT_TYPE_tradeWar_pTrade2 or type==G_FIGHT_TYPE_tradeWar_pTrade3 or type==G_FIGHT_TYPE_tradeWar_pTrade4 or type==G_FIGHT_TYPE_tradeWar_pTrade5 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_pTrade1,5)
		end
		if type==G_FIGHT_TYPE_tradeWar_aTrade1 or type==G_FIGHT_TYPE_tradeWar_aTrade2 or type==G_FIGHT_TYPE_tradeWar_aTrade3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_aTrade1,3)
		end
		if type==G_FIGHT_TYPE_tradeWar_aRob1 or type==G_FIGHT_TYPE_tradeWar_aRob2 or type==G_FIGHT_TYPE_tradeWar_aRob3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_tradeWar_aRob1,3)
		end
		if type==G_FIGHT_TYPE_trioWar1 or type==G_FIGHT_TYPE_trioWar2 or type==G_FIGHT_TYPE_trioWar3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_trioWar1,3)
		end
		if type==G_FIGHT_TYPE_hhzf1 or type==G_FIGHT_TYPE_hhzf2 or type==G_FIGHT_TYPE_hhzf3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_hhzf1,3)
		end
		if type==G_FIGHT_TYPE_hhzfb1 or type==G_FIGHT_TYPE_hhzfb2 or type==G_FIGHT_TYPE_hhzfb3 then
			heroList=self:getOtherCanSetBestHeroList(type,G_FIGHT_TYPE_hhzfb1,3)
		end
	end

	local tb = {0,0,0,0,0,0}

	local bestTanks={{},{},{},{},{},{}}
	for k,v in pairs(tempTanks) do
		if v and SizeOfTable(v)>0 then
			local fight=0
			if tankTb and v[3] then
				fight=v[3]
			else
				fight=tankVoApi:getBestTanksFighting(v[1],v[2])
			end
			bestTanks[k]={fight,k,v}
		else
			bestTanks[k]={}
		end
	end

    local function sortTb(a,b)
    	if a and b then
    		if a[1] and b[1] then
	    		if a[1]==b[1] then
	    			if a[2] and b[2] then
	    				return a[2]<b[2]
	    			end
	    		else
	    			return a[1]>b[1]
	    		end
	    	elseif a[2] and b[2] then
    			return a[2]<b[2]
	        end
	    end
    end
    table.sort(bestTanks,sortTb)

	for idx,tData in pairs(bestTanks) do
		if tData and SizeOfTable(tData)>0 then
			local k=tData[2]
			local v=tData[3]
			if k and v and SizeOfTable(v)>0 then
				local temHero=nil
				local temPower=0
				for m,n in pairs(heroList) do
					if self:isInQueueByHid(n.hid)==false then
						local heroPower=0
						for i,j in pairs(heroListCfg[n.hid].heroAtt) do
							heroPower=heroPower+j[1]*n.productOrder*10+j[2]*n.level*10
						end

						--将领装备
			            if base.he == 1 and heroEquipVoApi and equipCfg then
			                local hequipVo = heroEquipVoApi:getEquipVo(n.hid)
			            	local eattrs={}
			                for i=1,6 do
			                    local sid = "e"..i
			                    local upgrade=equipCfg[n.hid][sid].upgrade.att
			                    local grow=equipCfg[n.hid][sid].grow.att
			                    local awaken=equipCfg[n.hid][sid].awaken.att
			                    local qlevel=1
			                    local plevel=1
			                    local alevel=0
			                    if hequipVo and hequipVo.eList and hequipVo.eList[sid] then
			                        qlevel = hequipVo.eList[sid][1]
			                        plevel = hequipVo.eList[sid][2]
			                        alevel = hequipVo.eList[sid][3]
			                    end
			                    for k,v in pairs (grow)  do
			                        eattrs[k]=(eattrs[k] or 0) +v*qlevel
			                    end 
			                    for k,v in pairs (upgrade)  do
			                        eattrs[k]=(eattrs[k] or 0) +v*plevel
			                    end 
			                    for k,v in pairs (awaken)  do
			                        eattrs[k]=(eattrs[k] or 0) +v*alevel
			                    end
			                end

			                local point=0
			                for k,v in pairs(eattrs)  do
			                    if k=='first' and  k=='antifirst'  then
			                        point=point+v*4.5
			                    else
			                        point=point+v*10
			                    end
			                end
			                heroPower=heroPower+point
			            end

						for i,j in pairs(n.skill) do
							local effectValue=1
							local skillCfg=heroSkillCfg[i]
							if skillCfg.conditionType then
								local cType=tonumber(skillCfg.conditionType)
								if cType==21 then 	--前排生效
									effectValue=0
									if k<=3 then
										effectValue=1
									end
								elseif cType==22 then 	--后排生效
									effectValue=0
									if k>3 then
										effectValue=1
									end
								elseif cType>=26 and cType<=29 then 	--坦克类型
									effectValue=0
									local id=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
									local tType=tonumber(tankCfg[id].type)
									if cType==26 then	--坦克生效
										if tType==1 then
											effectValue=1
										end
									elseif cType==27 then 	--歼击车生效
										if tType==2 then
											effectValue=1
										end
									elseif cType==28 then 	--自行火炮生效
										if tType==4 then
											effectValue=1
										end
									elseif cType==29 then 	--火箭车生效
										if tType==8 then
											effectValue=1
										end
									end
								elseif cType==34 then
									effectValue=0
									local id=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
									local isSpecial=tonumber(tankCfg[id].isSpecial)
									if isSpecial and isSpecial==1 then
										effectValue=1
									end
								end
							end

							heroPower=heroPower+heroSkillCfg[i].skillPower*j*effectValue
						end
						if temHero==nil then
							temHero=n
						end

						if temPower==heroPower then
							local temHid=(tonumber(temHero.hid) or tonumber(RemoveFirstChar(temHero.hid)))
							local hid=(tonumber(n.hid) or tonumber(RemoveFirstChar(n.hid)))
							if temHid>hid then
								temHero=n
								temPower=heroPower
							end
						elseif temPower<heroPower then
							temHero=n
							temPower=heroPower
						end
					end
				end

				if temHero and temHero.hid then
					tb[k]=temHero.hid
					for m,n in pairs(heroList) do
						if temHero.hid==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	-- table.sort(heroList,function(a,b) return a.heroPower>b.heroPower end)

	return tb
end



function heroVoApi:getSoulHid(sid)
	return heroCfg.soul2hero[sid]
end

function heroVoApi:getSoulSid(hid)
	return heroListCfg[hid].fusionId
end

function heroVoApi:setTroopsByTb(tb)
	if tb~=nil then
		self.troopsTb=G_clone(tb)
	end
end
function heroVoApi:setTroopsByPos(pos,hid,type)
	self.troopsTb[pos]=hid
	if type then
		if type==7 or type==8 or type==9 then
			self:setServerWarHeroByIndex(type-6,pos,hid)
		elseif type==10 then
			self:setServerWarTeamHeroByPos(pos,hid)
		elseif type==13 or type==14 or type==15 then
			self:setWorldWarHeroByIndex(type-12,pos,hid)
		elseif type==4 then
			self:setAllianceHeroByIndex(pos,hid)
		elseif type==17 then
			self:setLocalWarHeroByPos(pos,hid)
		elseif type==18 then
			self:setLocalWarCurHeroByPos(pos,hid)
		elseif type==3 then
			self:setHeroTroopsByPos(pos,hid,type)
		elseif type==24 or type==25 or type==26 then
			self:setServerWarLocalHeroByIndex(type-23,pos,hid)
		elseif type==27 or type==28 or type==29 then
			self:setServerWarLocalCurHeroByIndex(type-26,pos,hid)
		elseif type==33 then
			self:setDimensionalWarHeroByPos(pos,hid)
		elseif type==39 then
			self:setAlienWeaponExploreHeroByPos(pos,hid)
		elseif type==42 then
			self:setMedalByPos(pos,hid)
		elseif type==45 then
			self:setChampionshipWarPersonalHeroByPos(pos,hid)
		elseif type==46 then
			self:setChampionshipWarHeroByPos(pos,hid)
		elseif type==47 then
			self:setPlayChallengeHeroTbByPos(pos,hid)
		elseif type==48 then
			self:setPlayEliteHeroTbByPos(pos,hid)
		elseif type==49 then
			self:setPlayExploreHeroTbByPos(pos,hid)
		elseif type==50 then
			self:setPlayMedalHeroTbByPos(pos,hid)
		elseif type==51 then
			self:setAcMedalByPos(pos,hid)
		elseif type==G_FIGHT_TYPE_4TH then
			self:set4thByPos(pos,hid)
		elseif type==G_warDirector_fleetType then
			self:setWarDirectHeroTbByPos(pos,hid)
		elseif type==G_troopType_unionDrill1 then
			self:setUnionDrillHeroByPos(pos,hid)
		elseif type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
			self:setPlatWarHeroByIndex(type-G_troopType_platWarTroop1+1,pos,hid)
		elseif type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
			self:setDefenceEnemyHeroByIndex(type-G_troopType_defenceEnemy_troop1+1,pos,hid)
		elseif G_checkAutoType(type) then
			self:setHeroTroopsByPos(pos, hid, type)
		end
	end
end
function heroVoApi:deletTroopsByPos(pos,type)
	self.troopsTb[pos]=0
	if type then
		if type==7 or type==8 or type==9 then
			self:deleteTroopsByIndex(type-6,pos)
		elseif type==4 then
			self:setTroopsByPos(pos,0,type)
		elseif type==3 then
			self:setHeroTroopsByPos(pos,0,type)
		elseif type==10 then
			self:setServerWarTeamHeroByPos(pos,0)
		elseif type==33 then
			self:setDimensionalWarHeroByPos(pos,0)
		elseif type==13 or type==14 or type==15 then
			self:setWorldWarHeroByIndex(type-12,pos,0)
		elseif type==17 then
			self:setLocalWarHeroByPos(pos,0)
		elseif type==18 then
			self:setLocalWarCurHeroByPos(pos,0)
		elseif type==24 or type==25 or type==26 then
			self:setServerWarLocalHeroByIndex(type-23,pos,0)
		elseif type==27 or type==28 or type==29 then
			self:setServerWarLocalCurHeroByIndex(type-26,pos,0)
		elseif type==42 then
			self:setMedalByPos(pos,0)
		elseif type==45 then
			self:setChampionshipWarPersonalHeroByPos(pos,0)
		elseif type==46 then
			self:setChampionshipWarHeroByPos(pos,0)
		elseif type==47 then
			self:setPlayChallengeHeroTbByPos(pos,0)
		elseif type==48 then
			self:setPlayEliteHeroTbByPos(pos,0)
		elseif type==49 then
			self:setPlayExploreHeroTbByPos(pos,0)
		elseif type==50 then
			self:setPlayMedalHeroTbByPos(pos,0)
		elseif type==51 then
			self:setAcMedalByPos(pos,0)
		elseif type==G_FIGHT_TYPE_4TH then
			self:set4thByPos(pos,0)
		elseif type==G_warDirector_fleetType then
			self:setWarDirectHeroTbByPos(pos,0)
		elseif type==G_troopType_unionDrill1 then
			self:setUnionDrillHeroByPos(pos,0)
		elseif type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
			self:setPlatWarHeroByIndex(type-G_troopType_platWarTroop1+1,pos,0)
		elseif type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
			self:setDefenceEnemyHeroByIndex(type-G_troopType_defenceEnemy_troop1+1,pos,0)
		elseif G_checkAutoType(type) then
			self:setHeroTroopsByPos(pos,0,type)
		end
	end
end
function heroVoApi:clearTroops()
	self.troopsTb={0,0,0,0,0,0}
	if AITroopsFleetVoApi and AITroopsFleetVoApi.clearAITroops then
		AITroopsFleetVoApi:clearAITroops()
	end
end

function heroVoApi:getTroopsHeroList()
	return self.troopsTb
end

function heroVoApi:getSelectHeroList()
	local hTb = G_clone(self.heroList)
    for k,v in pairs(self.troopsTb) do
    	for i,j in pairs(hTb) do
    		if v==j.hid then
    			table.remove(hTb,i)
    			break
    		elseif v and type(v)=="string" then
	    		local hidArr=Split(v,"-")
	    		if hidArr and hidArr[1] then
	    			if hidArr[1]==j.hid then
		    			table.remove(hTb,i)
		    			break
		    		end
		    	end
		    end
    	end
    end
    for k,v in pairs(self:allAtkHero()) do
    	for i,j in pairs(hTb) do
    		if v==j.hid then
    			table.remove(hTb,i)
    			break
    		end
    	end
    end
    return hTb
end

function heroVoApi:getRealiseSkillList(hid)
	if hid and self.realiseSkillList and self.realiseSkillList[hid] then
		return self.realiseSkillList[hid]
	else
		return {}
	end
end
function heroVoApi:setRealiseSkillList(hid,skillList)
	if hid and self.realiseSkillList then
		self.realiseSkillList[hid]={}
		if skillList then
			self.realiseSkillList[hid]=skillList
		end
	end
end

function heroVoApi:getHeroList()
    return self.heroList
end

function heroVoApi:getSoulList()
    return self.soulList
end

function heroVoApi:getHeroInfo()
    return self.info
end

function heroVoApi:getSoulNumListBySid(sid)
	local num = 0
    for k,v in pairs(self.soulList) do
    	if v.sid==sid then
    		num=v.num
    		return num
    	end
    end
    return num
end
function heroVoApi:addSoul(sid,num)
	local isHave= false
	for k,v in pairs(self.soulList) do
    	if v.sid==sid then
    		v.num=v.num+num
    		isHave=true
    	end
    end
    if isHave== false then
    	local vo = soulVo:new()
		vo:initWithData(sid,num)
		table.insert(self.soulList,vo)
    end
end

function heroVoApi:init(tb)
	require "luascript/script/config/gameconfig/heroFeatCfg"
    --self:clear()
	if tb~=nil then
		if tb.hero~=nil then
			self.heroList={}
			self:initHeroList(tb.hero)
		end
		if tb.soul~=nil then
			self.soulList={}
			self:initSoulList(tb.soul)
		end
		if tb.info~=nil then
			self.info={}
			self:initInfo(tb.info)
		end
		if tb.stats~=nil then
			self.stats={d={},m={},a={},z={}}
			self:initStats(tb.stats)
		end
		if(tb.feat~=nil)then
			self.currentHonorID=tb.feat[1]
			local hero=self:getCurrentHonorHero()
			if(hero)then
				hero.taskID=heroFeatCfg.heroQuest[self.currentHonorID][hero.productOrder - heroFeatCfg.fusionLimit + 1][tb.feat[2]][1]
				hero.taskProceed=tonumber(tb.feat[3]) or 0
			end
		end
		if tb.isrepair == 1 then -- 是否需要修理技能数据
			self.needRepairSkill = false
		end
		if(tb.hfeats~=nil)then
			for hid,taskIndex in pairs(tb.hfeats) do
				local hero=self:getHeroByHid(hid)
				if(hero)then
					if(taskIndex < 5)then
						hero.taskID=heroFeatCfg.heroQuest[hid][hero.productOrder - heroFeatCfg.fusionLimit + 1][taskIndex][1]
					else
						hero.taskID=-100
					end
					hero.taskProceed=0
				end
			end
		end
		if(tb.finfo~=nil)then
			self.realiseSkillList={}
			self.realiseSkillList=tb.finfo
		end
		if tb.exp~=nil then
			self:setExp(tb.exp)
		end

		if tb.anneal~=nil then
            heroTrialVoApi:formatData(tb.anneal,true)
		end

		heroAdjutantVoApi:initData(tb)

	end
end

function heroVoApi:setExp(exp)
	self.exp=exp
end
function heroVoApi:getExp()
	return self.exp
end

function heroVoApi:isInQueueByHid(hid)
	local isIn = false
	for k,v in pairs(heroVoApi:allAtkHero()) do
		if hid==v then
			isIn=true
		end
	end
	return isIn
end

function heroVoApi:isHomeHero(hid)
	local isIn = false
	for k,v in pairs(self:getDefHeroList()) do
		if hid==v then
			isIn=true
		end
	end
	return isIn
end


function heroVoApi:initHeroList(tb)
	for k,v in pairs(tb) do
		local vo = heroVo:new()
		vo:initWithData(k,v)
		table.insert( self.heroList,  vo)
	end

	for k,v in pairs(self.heroList) do
		local sort=0
		if heroVoApi:isInQueueByHid(v.hid) then
			sort=100
		end
		local sortId = v.productOrder*100000+v.level*1000+sort+(100-tonumber(RemoveFirstChar(v.hid)))
		v.sortId=sortId

		local heroPower=0
		for i,j in pairs(heroListCfg[v.hid].heroAtt) do
			heroPower=heroPower+j[1]*v.productOrder*10+j[2]*v.level*10
		end
		for m,n in pairs(v.skill) do
			heroPower=heroPower+heroSkillCfg[m].skillPower*n
		end
		v.heroPower=heroPower

	end
	table.sort(self.heroList,function(a,b) return a.sortId>b.sortId end)
	-- for k,v in pairs(self.heroList) do
	-- 	print("aa=",k,v.heroPower)
	-- end
end

function heroVoApi:initSoulList(tb)
	for k,v in pairs(tb) do
		local vo = soulVo:new()
		vo:initWithData(k,v)
		table.insert(self.soulList,vo)
	end
end

function heroVoApi:getShowSoul()
	local tb= G_clone(self.soulList)

	for j=1,#self.heroList do
		for i=1,#tb do
			if self.heroList[j].hid==heroCfg.soul2hero[tb[i].sid] then
				table.remove(tb,i)
				break
			end
		end
	end

	
	table.sort(tb,function(a,b) return a.sortId>b.sortId end)
	
	return tb
end

function heroVoApi:initStats(tb)
	self.stats=tb

	if self.stats.a then
		for k,v in pairs(self.stats.a) do
			-- 同步异星武器护航队列的将领信息
			if k=="aweapon1" then
				self:setAlienWeaponHeroList(1,v)
			elseif k=="aweapon2" then
				self:setAlienWeaponHeroList(2,v)
			elseif k=="aweapon3" then
				self:setAlienWeaponHeroList(3,v)
			end
		end
	end

	-- 战机革新死斗防守的将领
	if self.stats.z then
		local heroTb = self.stats.z[1]
		planeZjgxVoApi:setDefenseTroopsInfo({hero=heroTb})
	end
end

function heroVoApi:initInfo(tb)
	 --    "p": 4,
	 --    "pt": 1414080417,
	 --    "t": 1414079445,
	 --    "guide": 2,
	 --    "c": 2,
	 --    "pc": 2995
	-- self.info.commonLotteryNum=0 --c 普通已抽奖次数
	-- self.info.commonLotterySt=0 --t 上次普通抽奖时间
	self.info.advancedLotteryNum=0 --当日已用免费次数
	self.info.advancedLotterySt=0 --pt 上次高级抽奖时间
	self.info.advancedLotteryGold=0 --pc 上次高级抽奖金钱
	self.info.guide={0,0} --guide 已做过引导

	-- if tb.c~=nil then
	-- 	self.info.commonLotteryNum=tb.c
	-- end
	-- if tb.t~=nil then
	-- 	self.info.commonLotterySt=tb.t
	-- end
	if tb.fn~=nil then
		self.info.advancedLotteryNum=tb.fn
	end
	if tb.lft~=nil then
		self.info.advancedLotterySt=tb.lft
		if G_isToday(self.info.advancedLotterySt)==false then
			self.info.advancedLotteryNum=0
		end
	end
	if tb.pc~=nil then
		self.info.advancedLotteryGold=tb.pc
	end
	if tb.guide~=nil then
		if type(tb.guide)=="table" then
			for k,v in pairs(tb.guide) do
				if v==1 then
					self:setHeroGuide(1,1)
				end
				if v==2 then
					self:setHeroGuide(2,1)
				end
			end
		end
	end
end


function heroVoApi:isHasFreeLottery()
	if heroCfg.payTicketLimit>(self.info.advancedLotteryNum or 0) then
		return true, heroCfg.payTicketLimit-(self.info.advancedLotteryNum or 0)
	end
	return false,0
end

function heroVoApi:isFreeAdvancedLottery()
	if self.info.advancedLotterySt==nil then
		self.info.advancedLotterySt = 0
	end
	if self.info.advancedLotteryNum and tonumber(self.info.advancedLotteryNum)>=tonumber(heroCfg.payTicketLimit) then
		return 1
	elseif self and self.info and self.info.advancedLotterySt and (base.serverTime-self.info.advancedLotterySt<heroCfg.payTicketTime) then
		return 1,GetTimeStr(heroCfg.payTicketTime-(base.serverTime-self.info.advancedLotterySt))
    else
    	return 0
	end
end


function heroVoApi:getHeroName(hid)
	return getlocal(heroListCfg[hid].heroName)
end

function heroVoApi:getHeroDes(hid)
	return getlocal(heroListCfg[hid].heroDes)
end

function heroVoApi:getHeroNation(hid)
	return getlocal("nation_name_s"..heroListCfg[hid].national)

end



function heroVoApi:getHeroSoulName(hid)
	return getlocal("heroSoulName",{getlocal(heroListCfg[hid].heroName)})
end


function heroVoApi:getHeroIcon(id,productOrder,isShowStar,callback,isGray,isShowFire,hideStarBg,hotherData,paramTb)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")

	if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
	local function aCallback( ... )
		
	end
	if callback==nil then
		callback=aCallback
	end

	if isShowStar==nil then
		isShowStar=true
	end
	local hid=nil
	local iconBg=nil
	local imageStr = self.iconBgColorList[1]
	local icon=nil
	local bg=LuaCCSprite:createWithSpriteFrameName(imageStr,callback)
	if id then
		local hType=string.sub(id,1,1)
		if hType and hType=="s" then
			hid=heroCfg.soul2hero[id]
		else
			hid=id
		end
	end
	productOrder=tonumber(productOrder)
	if hid and hid~=0 and hid~="" then
		local heroId = tonumber(RemoveFirstChar(hid))
		if productOrder then
			imageStr = self.iconBgColorList[productOrder]
			bg=LuaCCSprite:createWithSpriteFrameName(imageStr,callback)
			-- G_heroImage[id]=imageStr
		end
		-- iconBg = CCSprite:createWithSpriteFrameName(imageStr)
		-- local heroImageStr ="ship/Hero_Icon/"..heroListCfg[hid].heroIcon
		-- if platCfg.platCfgHeroCartoonPhoto[G_curPlatName()]~=nil then

		-- 	heroImageStr ="ship/Hero_Icon_Cartoon/"..heroListCfg[hid].heroIcon
		-- end
		if paramTb and paramTb.showBg == false then
			bg:setOpacity(0)
			-- iconBg:setOpacity(0)
		end
		

		-- icon = CCSprite:create(heroImageStr)
		icon = CCSprite:createWithSpriteFrameName(heroListCfg[hid].heroIcon)
		if icon==nil then
			icon=CCSprite:createWithSpriteFrameName("blackHero.png")
		end
		-- if iconBg then
		-- 	iconBg:setPosition(getCenterPoint(icon))
		-- 	icon:addChild(iconBg)
		-- end

		local star=self:getHeroStars(productOrder)
		if star and star>0 and isShowStar==true then
			local starBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
			starBg:setContentSize(CCSizeMake(icon:getContentSize().width,32))
			starBg:setAnchorPoint(ccp(0.5,0))
			starBg:setOpacity(200)
			-- if heroId > 100 then
			-- 	starBg = CCSprite:createWithSpriteFrameName("heroRealBg.png")--史诗将领要用新的底框
			-- else
			--     starBg = CCSprite:createWithSpriteFrameName("heroBg.png")
			-- end
			starBg:setPosition(ccp(icon:getContentSize().width/2,0))
			icon:addChild(starBg,2)
			local starSize=30
			local num = star > 5 and 5 or star
			local posXTb = G_getIconSequencePosx(2,starSize,starBg:getContentSize().width/2,num)
			for i=1,num do
				local starSp
				if(i==3 and star > 5)then
					starSp=CCSprite:createWithSpriteFrameName("heroStar.png")
				else
					starSp=CCSprite:createWithSpriteFrameName("StarIcon.png")
				end
				starSp:setScale(starSize/starSp:getContentSize().width)
				starSp:setPosition(posXTb[i],starBg:getContentSize().height/2)
				starBg:addChild(starSp,1)
			end
		end
	else
		icon=CCSprite:createWithSpriteFrameName("blackHero.png")
		iconBg = CCSprite:createWithSpriteFrameName(imageStr)
		if iconBg then
			iconBg:setPosition(getCenterPoint(icon))
			bg:addChild(iconBg, -1)
		end
	end
	icon:setScale(0.97)
	icon:setPosition(getCenterPoint(bg))
	bg:addChild(icon)
	if isGray==true then
		local function tmpFunc()
      
	    end
	    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
	    maskSp:setOpacity(255)
	    maskSp:setContentSize(bg:getContentSize())
	    maskSp:setPosition(getCenterPoint(bg))
	    bg:addChild(maskSp,5)
	end
	-- if icon and isShowFire==true and productOrder and tonumber(productOrder) and tonumber(productOrder)>=5 then
	-- 	local fireBg=icon
	-- 	local borderFlame1,borderFlame2,borderFlame3,borderFlame4
	-- 	if(productOrder==5)then
	-- 		borderFlame1 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
	-- 		borderFlame2 = CCParticleSystemQuad:create("worldWar/fireBorderVertical02.plist")
	-- 		borderFlame3 = CCParticleSystemQuad:create("worldWar/fireBorderVertical02.plist")
	-- 		borderFlame4 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
	-- 	else
	-- 		borderFlame1 = CCParticleSystemQuad:create("public/hero/fireBorder_2.plist")
	-- 		borderFlame2 = CCParticleSystemQuad:create("public/hero/fireBorderVertical02_2.plist")
	-- 		borderFlame3 = CCParticleSystemQuad:create("public/hero/fireBorderVertical02_2.plist")
	-- 		borderFlame4 = CCParticleSystemQuad:create("public/hero/fireBorder_2.plist")
	-- 	end

	-- 	borderFlame1:setScaleX(0.37)
	-- 	borderFlame1:setPositionType(kCCPositionTypeGrouped)
	-- 	borderFlame1:setPosition(ccp(fireBg:getContentSize().width/2,fireBg:getContentSize().height-5))
	-- 	fireBg:addChild(borderFlame1)

	-- 	borderFlame2:setScaleY(1.35)
	-- 	borderFlame2:setPositionType(kCCPositionTypeGrouped)
	-- 	borderFlame2:setPosition(ccp(10,fireBg:getContentSize().height/2))
	-- 	fireBg:addChild(borderFlame2)

	-- 	borderFlame3:setScaleY(1.35)
	-- 	borderFlame3:setPositionType(kCCPositionTypeGrouped)
	-- 	borderFlame3:setPosition(ccp(fireBg:getContentSize().width,fireBg:getContentSize().height/2))
	-- 	fireBg:addChild(borderFlame3)
	-- 	if isShowStar~=true then
	-- 		borderFlame4:setScaleX(0.37)
	-- 		borderFlame4:setPositionType(kCCPositionTypeGrouped)
	-- 		borderFlame4:setPosition(ccp(fireBg:getContentSize().width/2,0))
	-- 		fireBg:addChild(borderFlame4)
	-- 	end
	-- end

	-- 显示将领副官标记
	local showAjt = true
	if hotherData and hotherData.showAjt~=nil then
		showAjt = hotherData.showAjt
	end
	if (isShowStar==true or showAjt==true) and base.adjSwitch==1 and productOrder and tonumber(productOrder)>=3 then --三阶及以上的将领会解锁副官功能故显示将领副官的图标
		if showAjt == true then
			local adjutants = {} --副官数据
			if hotherData and hotherData.adjutants then
				adjutants = hotherData.adjutants
			else
				local default = true
				if hotherData and hotherData.isDefault~=nil then
					default = hotherData.isDefault
				end
				if default == true then --默认取自己将领的副官数据
					local ajtTb = heroAdjutantVoApi:getAdjutant(id) or {}
					for k,v in pairs(ajtTb) do
						if v[3] and v[4] then
							table.insert(adjutants, {v[3],tonumber(v[4])})
						end
					end
				end
			end
			if SizeOfTable(adjutants)>0 then
				local adjutantCfg = heroAdjutantVoApi:getAdjutantCfg()
				local effectList = adjutantCfg.chainEffectList
				local adjutantLayer = CCSprite:createWithSpriteFrameName("adj_hero_capBg.png")
				adjutantLayer:setAnchorPoint(ccp(0.5,0))
				adjutantLayer:setPosition(bg:getContentSize().width/2,bg:getContentSize().height-4)
				adjutantLayer:setOpacity(0)
				bg:addChild(adjutantLayer,3)
				local ajtCount,ajtSpaceX = SizeOfTable(adjutants),2
				local iconWidth = 24
				local firstPosX = 134/2-(ajtCount*iconWidth+(ajtCount-1)*ajtSpaceX)/2
				local ajtcfg = adjutantCfg.adjutantList
				for k, v in pairs(adjutants) do
					if v and v[1] and v[2] then
						local cfg = ajtcfg[v[1]]
						local pic = "adj_hero_cap"..cfg.quality..".png"
						--副官图标
						local pointSp =CCSprite:createWithSpriteFrameName(pic)
						pointSp:setAnchorPoint(ccp(0,0.5))
						pointSp:setPosition(firstPosX+(k-1)*(iconWidth+ajtSpaceX),adjutantLayer:getContentSize().height/2-7)
						adjutantLayer:addChild(pointSp)
					end
				end
			end
		end
	end
	return bg
end

function heroVoApi:getHeroByHid(hid)
	local heroList=self:getHeroList()
	for k,v in pairs(heroList) do
		if hid and v.hid==hid then
			return v,k
		end
	end
	return nil
end

function heroVoApi:getSkillNeedPropIconBySid(sid,level,layerNum, lbY)
	local propsTb
	-- 如果配置取不到，则前端做兼容，取等级为1的配置
	if heroSkillCfg[sid].breach[level]==nil then 
		propsTb = heroSkillCfg[sid].breach[1].props
	else
		propsTb = heroSkillCfg[sid].breach[level].props
	end
	local isSuccessUpdate = true
	local propsTbClone = G_clone(propsTb)
	for k,v in pairs(propsTbClone) do
		propsTbClone[k]=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(k)))
	end
	local itemTb={p=propsTbClone}
	local pTab=FormatItem(itemTb)
	local propsSpTb={}
	local nameTb={}
	for k,v in pairs(pTab) do
		local icon=G_getItemIcon(v,100,true,layerNum)
		local str=bagVoApi:getItemNumId(v.id).."/"..propsTb["p"..v.id]
		local strLb=GetTTFLabel(str,G_t11)
		strLb:setPosition(ccp(icon:getContentSize().width/2,lbY and lbY or 15))
		icon:addChild(strLb)
		strLb:setTag(k)
		if bagVoApi:getItemNumId(v.id)<propsTb["p"..v.id] then
			strLb:setColor(G_ColorRed)
			isSuccessUpdate=false
		end
		table.insert(nameTb,v.name)
		table.insert(propsSpTb,icon)
	end


	return propsSpTb,isSuccessUpdate,propsTb,nameTb
end

function heroVoApi:getThrouhNeedPropIconBySid(hid,productOrder,layerNum)
	local propsTb = heroListCfg[hid].throuh[productOrder].props
	local sid = heroListCfg[hid].fusionId

	local isSuccessUpdate = true
	local propsTbClone = G_clone(propsTb)
	for k,v in pairs(propsTbClone) do
		propsTbClone[k]=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(k)))
	end
	local itemTb={p=propsTbClone}
	local pTab=FormatItem(itemTb)
	local propsSpTb={}
	if(heroListCfg[hid].throuh[productOrder].soul and heroListCfg[hid].throuh[productOrder].soul[sid])then
		local throuhNum=heroListCfg[hid].throuh[productOrder].soul[sid]
		local soulNum=self:getSoulNumListBySid(sid)
		local str=soulNum.."/"..throuhNum
		local strLb=GetTTFLabel(str,30)
		if soulNum<throuhNum then
			strLb:setColor(G_ColorRed)
			isSuccessUpdate=false
		end
		local hItemTab={h={}}
		hItemTab.h[sid]=soulNum
		local hTab=FormatItem(hItemTab)
		local heroItem=hTab[1]
		local icon=G_getItemIcon(heroItem,100,true,layerNum)
		icon:addChild(strLb)
		-- icon:setScale(0.7)
		table.insert(propsSpTb,icon)
		strLb:setPosition(ccp(icon:getContentSize().width/2,15))
		strLb:setTag(1)
	end

	for k,v in pairs(pTab) do
		local icon=G_getItemIcon(v,100,true,layerNum)
		local str=bagVoApi:getItemNumId(v.id).."/"..propsTb["p"..v.id]
		local strLb=GetTTFLabel(str,22)
		strLb:setPosition(ccp(icon:getContentSize().width/2,15))
		icon:addChild(strLb)
		strLb:setTag(k+1)
		if bagVoApi:getItemNumId(v.id)<propsTb["p"..v.id] then
			strLb:setColor(G_notOwnedColor)
			isSuccessUpdate=false
		else
			strLb:setColor(G_ownedColor)
		end
		table.insert(propsSpTb,icon)
	end 
	return propsSpTb,isSuccessUpdate,propsTb
end
function heroVoApi:getHeroLeftExp(heroVo)
	local exp = heroCfg.levelUP[heroVo.productOrder][heroVo.level+1]-heroVo.points+1
	local maxLv=heroCfg.heroLevel[heroVo.productOrder]
	if tonumber(heroVo.level)==tonumber(maxLv) then
		exp=exp-1
	end

	local haveExp = heroVo.points-heroCfg.levelUP[heroVo.productOrder][heroVo.level]

	local per = haveExp*100/(heroCfg.levelUP[heroVo.productOrder][heroVo.level+1]-heroCfg.levelUP[heroVo.productOrder][heroVo.level])
	return exp,per,haveExp
end

--获得奖励距离最大等级所需要的经验值
function heroVoApi:getHeroLeftExpMax(heroVo)
	local maxLevel =heroCfg.heroLevel[heroVo.productOrder]
	local playerLevel = playerVoApi:getPlayerLevel()
	if maxLevel > playerLevel then
		maxLevel = playerLevel
	end
	local exp = heroCfg.levelUP[heroVo.productOrder][maxLevel]-heroVo.points
	if exp < 0 then
		exp = 0
	end
	return exp
end

-- 一键升级  现在的经验最高能升多少级
function heroVoApi:canMaxUpLevel(heroVo,currentExp)
	local currentLv=heroVo.level
	local maxLv=heroCfg.heroLevel[heroVo.productOrder]
	local playerLv=playerVoApi:getPlayerLevel()
	if playerLv<maxLv then
		maxLv=playerLv
	end
	local upLv=0
	local oneNeedExp=0
	local allExp=0
	for i=currentLv+1,maxLv do
		local needExp = heroCfg.levelUP[heroVo.productOrder][i]-heroVo.points
		if i==currentLv+1 then
			oneNeedExp=needExp
		end
		if currentExp-needExp>=1 then
			upLv=upLv+1
			allExp=needExp
		else
			return upLv,allExp+1,oneNeedExp+1
		end
	end
	return upLv,allExp+1,oneNeedExp+1
end

-- 是否有经验书转换经验
function heroVoApi:isHaveBookChangeExp()
	local idTb={446,447,448}
	for k,v in pairs(idTb) do
		local num = bagVoApi:getItemNumId(v)
		if num>0 then
			return true
		end
	end
	return false
end

function heroVoApi:getAddBuffTb(heroVo)
	--提出战将领自身基础属性效果提升x%（增加类）公式=将领升级的属性值*（1+加成1+加成2……）
    local resAdd=G_addBuff("b39") or 0

	local tb = {}
	for k,v in pairs(heroListCfg[heroVo.hid].heroAtt) do
	    tb[k]=v[1]*heroVo.productOrder+v[2]*heroVo.level
	    tb[k] = math.floor(tb[k]*(1+resAdd)*100)/100
    end
    local tb2 = {}
    for k,v in pairs(heroListCfg[heroVo.hid].heroAtt) do
	    tb2[k]=v[1]*heroVo.productOrder+v[2]*(heroVo.level+1)
	    tb2[k] = math.floor(tb2[k]*(1+resAdd)*100)/100
    end

    return tb,tb2
end

function heroVoApi:getMaxBuffTb(heroVo)
    local maxTb = {}
    for k,v in pairs(heroListCfg[heroVo.hid].heroAtt) do
	    maxTb[k]=v[1]*heroVo.productOrder+v[2]*(heroCfg.heroLevel[heroVo.productOrder])
    end

    return maxTb
end

function heroVoApi:getHeroGuide(type)
	if self.info.guide==nil then
		self.info.guide={0,0}
	end
	if type and self.info.guide then
		return self.info.guide[type]
	end
	return 0
end
function heroVoApi:setHeroGuide(type,guide)
	if type and self.info.guide then
		self.info.guide[type]=guide
	end
end
function heroVoApi:isExistHero(hero)
	if hero and hero.hid and  self.heroList then
		for k,v in pairs(self.heroList) do
			if tostring(hero.hid)==tostring(v.hid) then
				return true
			end
		end
	end
	return false
end
function heroVoApi:getExistsHeroSoul(productOrder)
	if productOrder then
		local productOrder=tonumber(productOrder)
		if productOrder and heroCfg.fusion[productOrder] then
			return heroCfg.fusion[productOrder]/2
		end
	end
	return 0
end
function heroVoApi:getHeroStars(productOrder)
	local starNum=0
	if productOrder and tonumber(productOrder) then
		starNum=tonumber(productOrder)
	end
	return starNum
end

function heroVoApi:getNewHeroData(item,oldHeroList)
	local type
	local isHas=false
	local addNum=0
	local newProductOrder
	if item.type=="h" then
		if item.eType=="h" then
			if oldHeroList then
				for k,v in pairs(oldHeroList) do
					if item.key==v.hid then
						isHas=true
						addNum=self:getExistsHeroSoul(item.num)
						local hero=self:getHeroByHid(v.hid)
						if hero and hero.productOrder and v.productOrder then
							if hero.productOrder>v.productOrder then
								newProductOrder=hero.productOrder
							end
						end
					end
				end
			end
			type=1
		elseif item.eType=="s" then
			addNum=item.num
			type=2
		end
	end
	return type,isHas,addNum,newProductOrder
end

-- ifAwaken是否已经觉醒了，otherSid是否计算另外一个sid对应的值
function heroVoApi:getHeroSkillLvAndValue(hid,sid,productOrder,ifAwaken,otherSid,lv,hVoForDisplay)
	local isMax = false
	local hVo = hVoForDisplay or self:getHeroByHid(hid)
	local skillsCfg={}
	for k,v in pairs(heroListCfg[hid].skills) do
		if v[1]==sid then
			skillsCfg=v
			break
		end
	end
	local level
	if lv == nil and hVoForDisplay and hVoForDisplay.skillLv then
		lv = hVoForDisplay.skillLv
	end
	if(lv)then
		level=lv
	else
		level = hVo.skill[sid]
		if level==nil then
			local awakenSkill=equipCfg[hid]["e1"].awaken.skill
			if awakenSkill then
				sid=awakenSkill[sid]	
				level = hVo.skill[sid]
			else
				level = 0
			end
		end
	end
	if ifAwaken==true then
		skillsCfg=heroListCfg[hid].skills[1]
	end
	if #skillsCfg==0 then -- 宿命技能找不到配置，需要找到宿命技能的前置技能key去找配置
		local awakenSkill=equipCfg[hid]["e1"].awaken.skill
		if awakenSkill then
			for k,v in pairs(awakenSkill) do
				if v==sid then
					for kk,vv in pairs(heroListCfg[hid].skills) do
						if vv[1]==k then
							skillsCfg=vv
							break
						end
					end
				end
			end
		end
	end
	local maxSkillLv = skillsCfg[2][productOrder]
	if heroAdjutantVoApi:isOpen() then
		local adjPorpTb, adjPropValueTb = heroAdjutantVoApi:getExtraProperty(hid, 3)
		if adjPropValueTb and adjPropValueTb["skill"] then
			maxSkillLv = maxSkillLv + adjPropValueTb["skill"]
		end
	end
	local lvStr = G_LV()..level.."/"..maxSkillLv
	if level==0 then
		level=1
		lvStr=G_LV()..level
	end
	
	local skillAttType = heroSkillCfg[sid].attType
	local value=level*heroSkillCfg[sid].attValuePerLv*100
	local oldValue=0
	if ifAwaken==true and otherSid then
		oldValue = level*heroSkillCfg[otherSid].attValuePerLv*100
		value=value-oldValue
		skillAttType = heroSkillCfg[otherSid].attType
	end
	if ifAwaken==false and otherSid then
		oldValue = level*heroSkillCfg[otherSid].attValuePerLv*100
		value=oldValue-value
		skillAttType = heroSkillCfg[otherSid].attType
	end
	local valueStr,singleFlag=self:formatAttValueByType(skillAttType,value,true)
	local sv = value
	if singleFlag == true then
		sv = value/100
	end
	if hVo and hVo.skill and hVo.skill[sid] and maxSkillLv and hVo.skill[sid]>=maxSkillLv then
		isMax=true
	end
	return lvStr,valueStr,isMax,level,sid,sv
end

function heroVoApi:isHeroMaxLv(hid,productOrder)
	local isMax = false
	local hVo = self:getHeroByHid(hid)
	local maxLevel =heroCfg.heroLevel[productOrder]
	if hVo.level>=maxLevel then
		isMax=true
	end
	return isMax
end
function heroVoApi:getSkillIconBySid(sid)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroSkillsImage.plist")
	local nameStr=heroSkillCfg[sid].icon
	G_heroImage[sid]=nameStr
	if (tonumber(RemoveFirstChar(sid)) > 192 and tonumber(RemoveFirstChar(sid)) < 601) or (tonumber(RemoveFirstChar(sid)) > 692 and tonumber(RemoveFirstChar(sid)) < 887) then
		local attType = heroSkillCfg[sid].attType
		if attType=="reduce_dmg" then
			attType = "dmg"
		end
		return nameStr, attType~="" and "skill_"..attType..".png" or nil
	end
	return nameStr
end

--判断某将领是否有技能可以升级
function heroVoApi:checkIfSkillCanUpByHid(hid)
	if hid then
		local heroVo = self:getHeroByHid(hid)
		if heroVo then
			--普通技能
			local sbSkill=heroListCfg[hid].skills
			if sbSkill then
				for i=1,SizeOfTable(sbSkill) do
					if i <= heroVo.productOrder then--已解锁的技能
						local sid=sbSkill[i][1]
						local level = heroVo.skill[sid]
						if level==nil then
							local awakenSkill=equipCfg[hid]["e1"].awaken.skill
							sid=awakenSkill[sid]	
							level = heroVo.skill[sid]
						end
						--未达上限
						if level and level < sbSkill[i][2][heroVo.productOrder] then
	                        local propsTb
							-- 如果配置取不到，则前端做兼容，取等级为1的配置
							if heroSkillCfg[sid].breach[level]==nil then 
								propsTb = heroSkillCfg[sid].breach[1].props
							else
								propsTb = heroSkillCfg[sid].breach[level].props
							end
							local upFlag = true
							for k,v in pairs(propsTb) do
								if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(k))) < v then
									upFlag = false
									break
								end
							end
							if upFlag == true then
								return true
							end
						end
					end
				end
			end
		end
	end
	return false
end

-- 判断是否有将领可以升级
function heroVoApi:checkHasHeroCanUpgrade()
	local list = self:getHeroList()
	local playerLv=playerVoApi:getPlayerLevel()
	for k,v in pairs(list) do
		if self:isHeroMaxLv(v.hid,v.productOrder)==false then
			local hLv = v.level
			if self:getHeroLeftExp(v)<=heroVoApi:getExp() and hLv < playerLv  then
				return true
			end
		end
	end
	return false
end

-- 判断某个将领是否可以升级
function heroVoApi:checkHeroCanUpgrade(hid)
	if hid then
		local heroVo = self:getHeroByHid(hid)
		if heroVo then
			local curHeroLv=heroVo.level
			local playerLv=playerVoApi:getPlayerLevel()

			if self:isHeroMaxLv(heroVo.hid,heroVo.productOrder)==false then
				if self:getHeroLeftExp(heroVo)<=heroVoApi:getExp() and curHeroLv < playerLv then -- 经验够并且人物等级满足条件的时候才能升级
					return true
				end
			end
		end
	end
	return false
end

--检查英雄是否可以授勋
--param heroVo: 英雄的数据
--return true or false
function heroVoApi:checkCanHonor(heroVo)
	if(heroVo.level>=heroFeatCfg.levelLimit and heroVoApi:getHeroStars(heroVo.productOrder)==heroFeatCfg.fusionLimit)then
		return true
	else
		if heroVoApi:heroHonor2IsOpen()==true then
			if(heroVo.level>=heroFeatCfg.levelLimit2[1] and heroVoApi:getHeroStars(heroVo.productOrder)==heroFeatCfg.fusionLimit2[1])then
				return true
			end
		end
		return false
	end
end

--检查英雄是否已经授勋
--param heroVo: 英雄的数据
--return true or false
function heroVoApi:checkHonored(heroVo)
	local star=heroVoApi:getHeroStars(heroVo.productOrder)
	if(star==heroFeatCfg.fusionLimit + 1)then
		return true
	else
		if(heroVoApi:heroHonor2IsOpen())then
			if(star==heroFeatCfg.fusionLimit2[1] + 1)then
				return true,true
			end
		end
		return false
	end
end

--授勋等待完成（任务已经做完且授勋材料满足）
function heroVoApi:checkIfWaitToHonored(heroVo)
	if self:checkCanHonor(heroVo) == true then
		local hid = heroVo.hid
		local productOrder = heroVo.productOrder
		if self.currentHonorID and self.currentHonorID == hid then
			local taskCfg=heroFeatCfg.heroQuest[hid][productOrder - heroFeatCfg.fusionLimit + 1]
			if heroVo.taskID and heroVo.taskID == taskCfg[#taskCfg][1] and heroVo.taskProceed and heroVo.taskProceed >= taskCfg[#taskCfg][2] then
				local sid = heroListCfg[hid].fusionId
				if(heroListCfg[hid].throuh[productOrder].soul and heroListCfg[hid].throuh[productOrder].soul[sid])then
					local throuhNum=heroListCfg[hid].throuh[productOrder].soul[sid]
					local soulNum=self:getSoulNumListBySid(sid)
					if soulNum<throuhNum then
						return false
					end
				end
				local propsTb = heroListCfg[hid].throuh[productOrder].props
				local propsTbClone = G_clone(propsTb)
				for k,v in pairs(propsTbClone) do
					propsTbClone[k]=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(k)))
				end
				local itemTb={p=propsTbClone}
				local pTab=FormatItem(itemTb)
				for k,v in pairs(pTab) do
					if bagVoApi:getItemNumId(v.id)<propsTb["p"..v.id] then
						return false
					end
				end 
				return true
			end
		end
	end
	return false
end

--获取当前版本的将领最大品阶
function heroVoApi:getHeroMaxProduct()
	if(heroVoApi:heroHonor2IsOpen())then
		return 6
	elseif(heroVoApi:heroHonorIsOpen())then
		return 5
	else
		local unlockThroughLevel=playerVoApi:getMaxLvByKey("unlockThroughLevel")
		if(unlockThroughLevel==nil)then
			unlockThroughLevel=1
		end
		return math.min(unlockThroughLevel,4)
	end
end

--获取可以授勋的英雄列表
--return 一个table, 里面是所有可以授勋的英雄数据
function heroVoApi:getCanHonorHeroList()
	local result={}
	for k,v in pairs(self.heroList) do
		if(heroVoApi:checkCanHonor(v))then
			table.insert(result,v)
		end
	end
	return result
end

--获取已经授勋的英雄列表
--return 一个table, 里面是所有已授勋的英雄数据
function heroVoApi:getHonoredHeroList()
	local result={}
	for k,v in pairs(self.heroList) do
		if(heroVoApi:checkHonored(v))then
			table.insert(result,v)
		end
	end
	return result
end

--获取该英雄是否已经授勋
function heroVoApi:getIsHonored(hid)
	local isHonored=false
	if hid then
		local honoredHeroList=self:getHonoredHeroList()
		if honoredHeroList then
			for k,v in pairs(honoredHeroList) do
				if v and v.hid==hid then
					isHonored=true
				end
			end
		end
	end
	return isHonored
end

--获取当前正在觉醒的英雄vo
function heroVoApi:getCurrentHonorHero()
	if(self.currentHonorID)then
		for k,v in pairs(self.heroList) do
			if(v.hid==self.currentHonorID)then
				return v
			end
		end
	end
	return nil
end


--将领授勋: 接受授勋任务
--param hid: 要开始授勋任务的将领id
function heroVoApi:acceptHonorTask(hid,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("hero.honor",{type="accept",hid=hid})
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:heroHonorAccept(hid,onRequestEnd)
end

function heroVoApi:dropHonorTask(hid,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if(ret==true)then
			self.currentHonorID=nil
			eventDispatcher:dispatchEvent("hero.honor",{type="cancel",hid=hid})
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:heroHonorCancel(hid,onRequestEnd)
end

--将领授勋: 执行授勋, 分分钟从SB变NB
--param hid: 要授勋的英雄ID
function heroVoApi:wakeUp(hid,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			eventDispatcher:dispatchEvent("hero.honor",{type="success",hid=hid})
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:heroHonorWakeUp(hid,onRequestEnd)
end

--将领授勋: 完成授勋任务
--param hid: 要完成授勋任务的将领id
function heroVoApi:finishHonorTask(hid,cost,isAll,callback)
	local function onRequestEnd(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			playerVoApi:setGems(playerVoApi:getGems()-cost)
			eventDispatcher:dispatchEvent("hero.honor",{type="update",hid=hid})
			if(callback)then
				callback()
			end
		end
	end
	socketHelper:heroHonorFinish(hid,cost,isAll==true and 1 or 0,onRequestEnd)
end

----------以下跨服战英雄信息----------
--跨服战某一场英雄信息
function heroVoApi:getServerWarHeroList(index)
	if index and self["serverWarTroop"..index] then
		return self["serverWarTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--跨服战某一场设置英雄
function heroVoApi:setServerWarHeroList(index,heroList)
	if index then
		self["serverWarTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["serverWarTroop"..index][k]=v
				end
			end
		end
	end
end
--跨服战某一场设置英雄
function heroVoApi:setServerWarHeroByIndex(index,pos,hid)
	if index then
		if pos and self["serverWarTroop"..index] then
			self["serverWarTroop"..index][pos]=hid
		end
	end
end
--跨服战某一场可以设置的英雄
function heroVoApi:getCanSetHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["serverWarTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

function heroVoApi:isHaveCanFightHeroInExpedition()
	local isHave = false
	if SizeOfTable(self:getCanSetBestHeroListExpedition())>0 then
		isHave = true
	end
	return isHave
end

function heroVoApi:getBestHeroListExpedition()
	local herotb = G_clone(self.heroList)

	for k,v in pairs(expeditionVoApi:getDeadHero()) do
		for i=1,#herotb do
			if herotb[i].hid==v then
				table.remove(herotb, i)
				break
			end
		end
	end
	return herotb

end
function heroVoApi:getCanSetBestHeroListExpedition()
	local herotb = G_clone(self:getSelectHeroList())

	for k,v in pairs(expeditionVoApi:getDeadHero()) do
		for i=1,#herotb do
			if herotb[i].hid==v then
				table.remove(herotb, i)
				break
			end
		end
	end

	return herotb
end
--跨服战某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getCanSetBestHeroList(heroList,index)
	if heroList then
		for i=1,3 do
			if index~=i then
				for k,v in pairs(self["serverWarTroop"..i]) do
					for m,n in pairs(heroList) do
						if v~=0 and n.hid and v==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	return heroList
end
--清空跨服战某一场的英雄设置
function heroVoApi:deleteTroopsByIndex(index,pos)
	if index then
		if pos and self["serverWarTroop"..index] then
			self["serverWarTroop"..index][pos]=0
		else
			self["serverWarTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空跨服战英雄设置
function heroVoApi:clearServerWarTroops()
	self.serverWarTroop1={0,0,0,0,0,0}
	self.serverWarTroop2={0,0,0,0,0,0}
	self.serverWarTroop3={0,0,0,0,0,0}
end
--发送请求时，没有部队不设置英雄
--isSetTroops 不设置troops,只检测英雄是否对应有部队，不在设置部队发请求时使用
function heroVoApi:getBindFleetHeroList(heroList,tb,type,isSetTroops)
	if isSetTroops==nil then
		isSetTroops=true
	end
	if isSetTroops==true then
		for k,v in pairs(heroList) do
			if SizeOfTable(tb[k])==0 then
				self:setTroopsByPos(k,0,type)
			end
		end
		return heroList
	else
		local list = {0, 0, 0, 0, 0, 0}
		local temp = G_clone(heroList)
		for k, v in pairs(list) do
			if SizeOfTable(tb[k])==0 or temp[k] == nil then
				list[k]=0 
			else
				list[k]=temp[k]
			end
		end
		return list
	end
end
----------以上跨服战英雄信息----------

----------以下军团跨服战英雄信息----------
--清空军团跨服战英雄设置
function heroVoApi:clearServerWarTeamTroops()
	self.serverWarTeamTroops={0,0,0,0,0,0}
end
--军团跨服战英雄信息
function heroVoApi:getServerWarTeamHeroList()
	if self.serverWarTeamTroops then
		return self.serverWarTeamTroops
	end
	return {0,0,0,0,0,0}
end
--军团跨服战设置英雄
function heroVoApi:setServerWarTeamHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.serverWarTeamTroops[k]=v
			else
				self.serverWarTeamTroops[k]=0
			end
		end
	end
end
--军团跨服战某一个位置设置英雄
function heroVoApi:setServerWarTeamHeroByPos(pos,hid)
	if pos and self.serverWarTeamTroops then
		self.serverWarTeamTroops[pos]=hid
	else
		self.serverWarTeamTroops={0,0,0,0,0,0}
	end
end

--清空军团跨服战当前英雄设置
function heroVoApi:clearServerWarTeamCurTroops()
	self.serverWarTeamCurTroops={0,0,0,0,0,0}
end
--军团跨服战当前英雄信息
function heroVoApi:getServerWarTeamCurHeroList()
	if self.serverWarTeamCurTroops then
		return self.serverWarTeamCurTroops
	end
	return {0,0,0,0,0,0}
end
--军团跨服战设置当前英雄
function heroVoApi:setServerWarTeamCurHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.serverWarTeamCurTroops[k]=v
			else
				self.serverWarTeamCurTroops[k]=0
			end
		end
	end
end
--军团跨服战某一个位置设置当前英雄
function heroVoApi:setServerWarTeamCurHeroByPos(pos,hid)
	if pos and self.serverWarTeamCurTroops then
		self.serverWarTeamCurTroops[pos]=hid
	else
		self.serverWarTeamCurTroops={0,0,0,0,0,0}
	end
end

----------以上军团跨服战英雄信息----------
function heroVoApi:getNewHeroChat(hid)
	if hid then
		local heroList=heroVoApi:getHeroList()
		for k,v in pairs(heroList) do
			if v and v.hid and v.hid==hid then
				if v.productOrder and v.productOrder>=2 then
					local star=self:getHeroStars(v.productOrder)
					local name=self:getHeroName(v.hid)
	                local message={key="conGetNewHero",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),star,name}}
	                chatVoApi:sendSystemMessage(message)
	            end
			end
		end
	end
end






-- --是否开发将领授勋
-- function heroVoApi:heroHonorIsOpen()
-- 	local unlockThroughLevel=playerVoApi:getMaxLvByKey("unlockThroughLevel")
-- 	if base.herofeat and base.herofeat==1 and unlockThroughLevel and unlockThroughLevel>=5 then
-- 		return true
-- 	else
-- 		return false
-- 	end
-- end

function heroVoApi:checkIfRealHero(heroHid)
	return tonumber(RemoveFirstChar(heroHid)) > 100
end

----------以上将领领悟----------

----------以下区域战将领----------
--清空区域战英雄设置
function heroVoApi:clearLocalWarTroops()
	self.localWarTroops={0,0,0,0,0,0}
end
--军团区域战英雄信息
function heroVoApi:getLocalWarHeroList()
	if self.localWarTroops then
		return self.localWarTroops
	end
	return {0,0,0,0,0,0}
end
--军团区域战设置英雄
function heroVoApi:setLocalWarHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.localWarTroops[k]=v
			else
				self.localWarTroops[k]=0
			end
		end
	end
end
--区域战某一个位置设置英雄
function heroVoApi:setLocalWarHeroByPos(pos,hid)
	if pos and self.localWarTroops then
		self.localWarTroops[pos]=hid
	else
		self.localWarTroops={0,0,0,0,0,0}
	end
end
function heroVoApi:clearLocalWarCurTroops()
	self.localWarCurTroops={0,0,0,0,0,0}
end
--军团区域战当前英雄信息
function heroVoApi:getLocalWarCurHeroList()
	if self.localWarCurTroops then
		return self.localWarCurTroops
	end
	return {0,0,0,0,0,0}
end
--军团区域战设置当前英雄
function heroVoApi:setLocalWarCurHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.localWarCurTroops[k]=v
			else
				self.localWarCurTroops[k]=0
			end
		end
	end
end
--区域战当前某一个位置设置英雄
function heroVoApi:setLocalWarCurHeroByPos(pos,hid)
	if pos and self.localWarCurTroops then
		self.localWarCurTroops[pos]=hid
	else
		self.localWarCurTroops={0,0,0,0,0,0}
	end
end
----------以上区域战将领----------

----------以下抵抗叛军将领----------
--抵抗叛军某一支部队英雄信息
function heroVoApi:getDefenceEnemyHeroList(index)
	if index and self["defenceEnemyTroop"..index] then
		return self["defenceEnemyTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--抵抗叛军某一支部队设置英雄
function heroVoApi:setDefenceEnemyHeroList(index,heroList)
	if index then
		self["defenceEnemyTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["defenceEnemyTroop"..index][k]=v
				end
			end
		end
	end
end
--抵抗叛军某一支部队设置某个位置的英雄
function heroVoApi:setDefenceEnemyHeroByIndex(index,pos,hid)
	if index then
		if pos and self["defenceEnemyTroop"..index] then
			self["defenceEnemyTroop"..index][pos]=hid
		end
	end
end

-- 获取全部能上阵的将领
function heroVoApi:getDefenceEnemyCanSetHeroList()
	local heroList=G_clone(self:getSelectHeroList())
	for i=1,4 do
		for k,v in pairs(self["defenceEnemyTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

-- 最大战力推荐的英雄
function heroVoApi:getDefenceEnemyCanSetBestHeroList(heroList, index)
	if heroList then
		for i=1,4 do
			if index~=i then
				for k,v in pairs(self["defenceEnemyTroop"..i]) do
					for m,n in pairs(heroList) do
						if v~=0 and n.hid and v==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	return heroList
end

--清空抵抗叛军某一支部队的英雄设置
function heroVoApi:deleteDefenceEnemyTroopsByIndex(index,pos)
	if index then
		if pos and self["defenceEnemyTroop"..index] then
			self["defenceEnemyTroop"..index][pos]=0
		else
			self["defenceEnemyTroop"..index]={0,0,0,0,0,0}
		end
	end
end

-- 清空抵抗叛军英雄设置
function heroVoApi:clearDefenceEnemyTroops()
	self.defenceEnemyTroop1={0,0,0,0,0,0}
    self.defenceEnemyTroop2={0,0,0,0,0,0}
    self.defenceEnemyTroop3={0,0,0,0,0,0}
	self.defenceEnemyTroop4={0,0,0,0,0,0}
end

----------以上抵抗叛军将领----------

--英雄是否完全一样
function heroVoApi:isSameHero(hero1,hero2)
	local isSame=true
	if hero1 and hero2 then
		for k,v in pairs(hero1) do
			-- if hero2[k]==nil or hero2[k]~=v then
			-- 	isSame=false
			-- end
			-- print("hero2[k],v",hero2[k],v)
			if hero2[k]==nil then
				isSame=false
			elseif hero2[k]~=v then
				if type(v)=="string" then
					local heroArr=Split(v,"-")
					if heroArr and heroArr[1] and heroArr[2] and heroArr[3] then
						local hid,productOrder,level=heroArr[1],tonumber(heroArr[2]),tonumber(heroArr[3])
						if hero2[k]==hid then
							local hvo=self:getHeroByHid(hid)
							-- print("hid,productOrder,level",hid,productOrder,level)
							-- print("hvo.hid,hvo.productOrder,hvo.level",hvo.hid,hvo.productOrder,hvo.level)
							if hvo==nil then
								isSame=false
							elseif hvo and (hvo.hid~=hid or hvo.productOrder~=productOrder or hvo.level~=level) then
								isSame=false
							end
						else
							isSame=false
						end
					else
						isSame=false
					end
				else
					isSame=false
				end
			end
		end
		-- print("isSame",isSame)
	end
	return isSame
end

----------以下新军团战将领----------
--清空新军团战英雄设置
function heroVoApi:clearAllianceWar2Troops()
	self.allianceWar2Troops={0,0,0,0,0,0}
end
--新军团战英雄信息
function heroVoApi:getAllianceWar2HeroList()
	if self.allianceWar2Troops then
		return self.allianceWar2Troops
	end
	return {0,0,0,0,0,0}
end
--新军团战设置英雄
function heroVoApi:setAllianceWar2HeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.allianceWar2Troops[k]=v
			else
				self.allianceWar2Troops[k]=0
			end
		end
	end
end
--新军团战某一个位置设置英雄
function heroVoApi:setAllianceWar2HeroByPos(pos,hid)
	if pos and self.allianceWar2Troops then
		self.allianceWar2Troops[pos]=hid
	else
		self.allianceWar2Troops={0,0,0,0,0,0}
	end
end
--清空新军团战当前英雄设置
function heroVoApi:clearAllianceWar2CurTroops()
	self.allianceWar2CurTroops={0,0,0,0,0,0}
end
--新军团战当前英雄信息
function heroVoApi:getAllianceWar2CurHeroList()
	if self.allianceWar2CurTroops then
		return self.allianceWar2CurTroops
	end
	return {0,0,0,0,0,0}
end
--新军团战设置当前英雄
function heroVoApi:setAllianceWar2CurHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.allianceWar2CurTroops[k]=v
			else
				self.allianceWar2CurTroops[k]=0
			end
		end
	end
end
--新军团战当前某一个位置设置英雄
function heroVoApi:setAllianceWar2CurHeroByPos(pos,hid)
	if pos and self.allianceWar2CurTroops then
		self.allianceWar2CurTroops[pos]=hid
	else
		self.allianceWar2CurTroops={0,0,0,0,0,0}
	end
end
----------以上新军团战将领----------

----------以下异元战场报名将领----------
--清空英雄设置
function heroVoApi:clearDimensionalWarTroops()
	self.dimensionalWarTroops={0,0,0,0,0,0}
	self.dimensionalWarTroopsData={0,0,0,0,0,0}
end
-- function heroVoApi:getDimensionalWarTroopsData()
-- 	if self.dimensionalWarTroopsData then
-- 		return self.dimensionalWarTroopsData
-- 	end
-- 	return {0,0,0,0,0,0}
-- end
-- function heroVoApi:setDimensionalWarTroopsData(heroList)
-- 	if heroList then
-- 		for k,v in pairs(heroList) do
-- 			if v and (type(v)=="string" or type(v)=="number") then
-- 				self.dimensionalWarTroopsData[k]=v
-- 			else
-- 				self.dimensionalWarTroopsData[k]=0
-- 			end
-- 		end
-- 	end
-- end
--英雄信息
function heroVoApi:getDimensionalWarHeroList()
	if self.dimensionalWarTroops then
		return self.dimensionalWarTroops
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setDimensionalWarHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.dimensionalWarTroops[k]=v
			else
				self.dimensionalWarTroops[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setDimensionalWarHeroByPos(pos,hid)
	if pos and self.dimensionalWarTroops then
		self.dimensionalWarTroops[pos]=hid
	else
		self.dimensionalWarTroops={0,0,0,0,0,0}
	end
end
----------以上异元战场报名将领----------


----------以下世界争霸英雄信息----------
--世界争霸某一场英雄信息
function heroVoApi:getWorldWarHeroList(index)
	if index and self["worldWarTroop"..index] then
		return self["worldWarTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--世界争霸某一场设置英雄
function heroVoApi:setWorldWarHeroList(index,heroList)
	if index then
		self["worldWarTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["worldWarTroop"..index][k]=v
				end
			end
		end
	end
end
--世界争霸某一场设置英雄
function heroVoApi:setWorldWarHeroByIndex(index,pos,hid)
	if index then
		if pos and self["worldWarTroop"..index] then
			self["worldWarTroop"..index][pos]=hid
		end
	end
end
--世界争霸某一场可以设置的英雄
function heroVoApi:getWorldWarCanSetHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["worldWarTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

--世界争霸某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getWorldWarCanSetBestHeroList(heroList,index)
	if heroList then
		for i=1,3 do
			if index~=i then
				for k,v in pairs(self["worldWarTroop"..i]) do
					for m,n in pairs(heroList) do
						if v~=0 and n.hid and v==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	return heroList
end
--清空世界争霸某一场的英雄设置
function heroVoApi:deleteWorldWarTroopsByIndex(index,pos)
	if index then
		if pos and self["worldWarTroop"..index] then
			self["worldWarTroop"..index][pos]=0
		else
			self["worldWarTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空世界争霸英雄设置
function heroVoApi:clearWorldWarTroops()
    self.worldWarTroop1={0,0,0,0,0,0}
    self.worldWarTroop2={0,0,0,0,0,0}
    self.worldWarTroop3={0,0,0,0,0,0}
end
--英雄是否完全一样
function heroVoApi:isSameHero(hero1,hero2)
	local isSame=true
	if hero1 and hero2 then
		for k,v in pairs(hero1) do
			-- if hero2[k]==nil or hero2[k]~=v then
			-- 	isSame=false
			-- end
			-- print("hero2[k],v",hero2[k],v)
			if hero2[k]==nil then
				isSame=false
			elseif hero2[k]~=v then
				if type(v)=="string" then
					local heroArr=Split(v,"-")
					if heroArr and heroArr[1] and heroArr[2] and heroArr[3] then
						local hid,productOrder,level=heroArr[1],tonumber(heroArr[2]),tonumber(heroArr[3])
						if hero2[k]==hid then
							local hvo=self:getHeroByHid(hid)
							-- print("hid,productOrder,level",hid,productOrder,level)
							-- print("hvo.hid,hvo.productOrder,hvo.level",hvo.hid,hvo.productOrder,hvo.level)
							if hvo==nil then
								isSame=false
							elseif hvo and (hvo.hid~=hid or hvo.productOrder~=productOrder or hvo.level~=level) then
								isSame=false
			end
						else
							isSame=false
		end
					else
						isSame=false
	end
				else
					isSame=false
				end
			end
		end
		-- print("isSame",isSame)
	end
	return isSame
end

----------以上世界争霸英雄信息----------

-- 两个位置交换英雄
function heroVoApi:exchangeHerosByType(type,id1,id2)
 	local tempTab = heroVoApi:getTroopsHeroList()
    local tab1 = tempTab[id1]
    tempTab[id1] = tempTab[id2]
    if type==3 or type==10 or type==42 or type==47 or type==48 or type==49 or type==50 or type==51 or type==G_FIGHT_TYPE_4TH or type==G_warDirector_fleetType or type==G_troopType_unionDrill1 or type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 or type==G_troopType_defenceEnemy_troop1 or type==G_troopType_defenceEnemy_troop2 or type==G_troopType_defenceEnemy_troop3 or type==G_troopType_defenceEnemy_troop4 then
    	self:setTroopsByPos(id1,tempTab[id1],type)
    	self:setTroopsByPos(id2,tab1,type)
    else
    	if G_checkAutoType(type) then
			self:setTroopsByPos(id1,tempTab[id1],type)
			self:setTroopsByPos(id2,tab1,type)
		end
    end
    tempTab[id2] = tab1
end
----------以上世界争霸英雄信息----------

----------以下将领领悟----------
function heroVoApi:getHeroHonorSkillLvAndValue(hid,sid,productOrder,lv)
	local isMax = false
	local hVo = self:getHeroByHid(hid)
	local level=0
	local skillList=hVo.honorSkill
	if(lv)then
		level=lv
	else
		for k,v in pairs(skillList) do
			if v and v[1] and v[2] then
				if sid==v[1] then
					level=v[2]
	    		end
    		end
    	end
    end
	local maxLv = self:getSkillMaxLevel(hid)
	if level==0 then
		level=1
    end
	local lvStr = G_LV()..level--.."/"..maxLv
	if level>=maxLv then
		isMax=true
    end
	
	local value=level*heroSkillCfg[sid].attValuePerLv*100
	local valueStr=self:formatAttValueByType(heroSkillCfg[sid].attType,value,true)

	return lvStr,valueStr,isMax,level
end

--获取英雄资质等级和对应的字母等级和颜色 realiseNum 领悟次数
function heroVoApi:getQualityLevel(realiseNum)
	local qualityLevel,qualityStr,color=0,"",G_ColorWhite
	if realiseNum and heroFeatCfg then
		if heroFeatCfg.aptitude then
			for k,v in pairs(heroFeatCfg.aptitude) do
				if realiseNum>=v then
					qualityLevel=k-1
				end
			end
		end
		if qualityLevel and heroFeatCfg.qualificationLevel and heroFeatCfg.qualificationLevel[qualityLevel+1] then
			local levelTab=heroFeatCfg.qualificationLevel[qualityLevel+1]
			if levelTab and SizeOfTable(levelTab)>0 then
				qualityStr=levelTab[1]
				color=self:getQualityLevelColor(levelTab[2])
			end
		end
	end
	return qualityLevel,qualityStr,color
end

--获取英雄资质等级对应的颜色
function heroVoApi:getQualityLevelColor(colorType)
	local color=G_attributeColor
	if colorType then
		if colorType==1 then
			color=G_attributeColor
		elseif colorType==2 then
			color=G_PropertyColor18
		elseif colorType==3 then
			color=G_PropertyColor19
		elseif colorType==4 then
			color=G_PropertyColor20
		elseif colorType==5 then
			color=G_PropertyColor21
		elseif colorType==6 then
			color=G_PropertyColor22
		end
	end
	return color
end

--获取英雄领悟的技能最大等级 配置的skillLevelLimit-10+英雄资质等级(根据领悟次数取配置)
function heroVoApi:getSkillMaxLevel(hid)
	local skillMaxLevel=25
	local isLevelMax=false
	if hid and heroListCfg[hid] and heroListCfg[hid].skillLevelLimit then
		local maxLevel=heroListCfg[hid].skillLevelLimit
		if heroAdjutantVoApi:isOpen() then
			local adjPorpTb, adjPropValueTb = heroAdjutantVoApi:getExtraProperty(hid, 2)
			if adjPropValueTb and adjPropValueTb["exploit"] then
				maxLevel = maxLevel + adjPropValueTb["exploit"]
			end
		end
		skillMaxLevel=maxLevel-10
		local heroVo=self:getHeroByHid(hid)
		if heroVo and heroVo.realiseNum then
			local qualityLevel=self:getQualityLevel(heroVo.realiseNum)
			skillMaxLevel=skillMaxLevel+qualityLevel
			if skillMaxLevel>=maxLevel then
				isLevelMax=true
			end
		end
	end
	return skillMaxLevel,isLevelMax
end

--获取领悟技能的索引
function heroVoApi:getHonorSidIndex(hid,sid)
	local realiseSkillList=self:getRealiseSkillList(hid)
	if hid and sid then
		for k,v in pairs(realiseSkillList) do
			for m,n in pairs(v) do
				if m==sid then
					return k
				end
			end
		end
	end
    return 0
end

--领悟
function heroVoApi:realiseSkillUpdate(hid,realiseID,skillTab)
    self:setRealiseSkillList(hid,skillTab)
	if self.heroList and hid then
		for k,v in pairs(self.heroList) do
			if hid and v.hid==hid then
				v.realiseID=realiseID
				v.realiseNum=v.realiseNum+1
			end
		end
	end
end

--获取已经使用领悟技能
function heroVoApi:getUsedRealiseSkill(hid)
	if hid then
		local heroList=self:getHeroList()
		if heroList and SizeOfTable(heroList)>0 then
			for k,v in pairs(heroList) do
				if v and v.hid==hid and v.honorSkill and #v.honorSkill>0 then
					return v.honorSkill
				end
			end
		end
	end
	return {}
end

--根据hid获取领悟消耗金币
function heroVoApi:getGemCost(hid)
	local gemCost=0
	if heroFeatCfg and heroFeatCfg.gemCost and heroFeatCfg.gemCost[1] then
		gemCost=heroFeatCfg.gemCost[1]
			end
	local hero=self:getHeroByHid(hid)
	if hero and hero.realiseNum then
		local rNum=hero.realiseNum+1
		if rNum>SizeOfTable(heroFeatCfg.gemCost) then
			rNum=SizeOfTable(heroFeatCfg.gemCost)
		end
		gemCost=heroFeatCfg.gemCost[rNum]
	end
	return gemCost
end
--根据hid获取领悟道具
function heroVoApi:getPropItem(hid)
	local propItem
	local propCost
	if heroFeatCfg and heroFeatCfg.propCost and heroFeatCfg.propCost[1] then
		propCost=heroFeatCfg.propCost[1]
	end
	local hero=self:getHeroByHid(hid)
	if hero and hero.realiseNum then
		local rNum=hero.realiseNum+1
		if rNum>SizeOfTable(heroFeatCfg.propCost) then
			rNum=SizeOfTable(heroFeatCfg.propCost)
		end
		propCost=heroFeatCfg.propCost[rNum]
	end
	if propCost then
		local propItemTab=FormatItem(propCost)
		if propItemTab and propItemTab[1] then
			propItem=propItemTab[1]
		end
	end
	return propItem
end

--根据技能等级获取技能的颜色
--param lv: 技能的等级
--return: 一个ccc3颜色
function heroVoApi:getSkillColorByLv(level)
	local colorIndex
	if(heroCfg.skillLvColor[level])then
		colorIndex=heroCfg.skillLvColor[level]
	end
	if(colorIndex>=6)then
		return G_PropertyColor22
	elseif(colorIndex==5)then
		return G_PropertyColor21
	elseif(colorIndex==4)then
		return G_PropertyColor20
	elseif(colorIndex==3)then
		return G_PropertyColor19
	elseif(colorIndex==2)then
		return G_PropertyColor18
	else
		return G_attributeColor
	end
end

--处理后台推送
function heroVoApi:dealWithServerPush(type,data)
	if(type=="feat")then
		self.currentHonorID=data[1]
		local hero=self:getCurrentHonorHero()
		if(hero)then
			local tip
			local taskIndex=tonumber(data[2])
			local taskProceed=tonumber(data[3])
			hero.taskID=heroFeatCfg.heroQuest[self.currentHonorID][hero.productOrder - heroFeatCfg.fusionLimit + 1][taskIndex][1]
			hero.taskProceed=taskProceed or 0
			local delayShow,showTaskID
			if(taskProceed==0 and taskIndex>1)then
				tip=getlocal("hero_honor_completeTip",{taskIndex - 1})
				showTaskID=heroFeatCfg.heroQuest[self.currentHonorID][hero.productOrder - heroFeatCfg.fusionLimit + 1][taskIndex - 1][1]
			else
				showTaskID=hero.taskID
				local maxProceed=heroFeatCfg.heroQuest[self.currentHonorID][hero.productOrder - heroFeatCfg.fusionLimit + 1][taskIndex][2]
				if(taskProceed>=maxProceed)then
					tip=getlocal("hero_honor_completeTip",{taskIndex})
				else
					if(showTaskID=="t9")then
						local proceedStr,totalStr
						if(taskProceed==nil or taskProceed==0)then
							proceedStr=heroFeatCfg.qualificationLevel[1][1] or 0
						else
							proceedStr=heroFeatCfg.qualificationLevel[taskProceed][1] or 0
						end
						totalStr=heroFeatCfg.qualificationLevel[maxProceed][1] or 0
						tip=getlocal("hero_honor_proceedTip",{proceedStr,totalStr})
					else
						tip=getlocal("hero_honor_proceedTip",{taskProceed,maxProceed})
					end
				end
			end
			--2347的任务都是要求胜利后才算进度, 所以要延迟显示tip, 其他的任务都是当时显示tip即可
			if(showTaskID=="t2" or showTaskID=="t3" or showTaskID=="t4" or showTaskID=="t7" or showTaskID=="t14")then
				local function showTipListener(event,data)
					eventDispatcher:removeEventListener("battle.close",heroVoApi.showTipListener)
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tip,30)
				end
				if(heroVoApi.showTipListener)then
					eventDispatcher:removeEventListener("battle.close",heroVoApi.showTipListener)
				end
				heroVoApi.showTipListener=showTipListener
				eventDispatcher:dispatchEvent("hero.honor",{type="update"})
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tip,30)
			end
		end
	end
end
--打开将领领悟界面
function heroVoApi:showHeroRealiseDialog(hero,layerNum,parent)
	require "luascript/script/game/scene/gamedialog/heroDialog/heroRealiseDialog"
    local td=heroRealiseDialog:new(hero,layerNum,parent)
	local tbArr={}
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("hero_honor_realise"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

--是否开发将领授勋
function heroVoApi:heroHonorIsOpen()
	local unlockThroughLevel=playerVoApi:getMaxLvByKey("unlockThroughLevel")
	if base.herofeat and base.herofeat==1 and unlockThroughLevel and unlockThroughLevel>=5 then
		return true
	else
		return false
	end
end

--是否开放将领二次授勋
function heroVoApi:heroHonor2IsOpen()
	local unlockThroughLevel=playerVoApi:getMaxLvByKey("unlockThroughLevel")
	if base.herofeat==1 and base.herofeat2==1 and unlockThroughLevel and unlockThroughLevel>=5 then
		return true
	else
		return false
	end
end

----------以上将领领悟----------

function heroVoApi:getNewYearBossHeroList()
	return self.newYearBossTroops
end

function heroVoApi:setNewYearBossHeroList(tb)
	if tb==nil then
		tb={0,0,0,0,0,0}
	end
	self.newYearBossTroops=tb
end

function heroVoApi:getAcMedalHeroList()
	return self.acMedalTroops
end

function heroVoApi:setAcMedalHeroList(tb)
	if tb==nil then
		tb={0,0,0,0,0,0}
	end
	self.acMedalTroops=tb
end

function heroVoApi:get4thHeroList()
	return self.ac4thTroops
end

function heroVoApi:set4thHeroList(tb)
	if tb==nil then
		tb={0,0,0,0,0,0}
	end
	self.ac4thTroops=tb
end
----------以上将领领悟----------


----------以下异星武器护航任务英雄信息----------
--异星武器某个任务英雄信息
function heroVoApi:getAlienWeaponHeroList(index)
	if index and self["alienWeaponTroop"..index] then
		return self["alienWeaponTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--异星武器某个任务设置英雄
function heroVoApi:setAlienWeaponHeroList(index,heroList)
	if index then
		self["alienWeaponTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["alienWeaponTroop"..index][k]=v
				end
			end
		end
	end
end
--异星武器某个任务设置英雄
function heroVoApi:setAlienWeaponHeroByIndex(index,pos,hid)
	if index then
		if pos and self["alienWeaponTroop"..index] then
			self["alienWeaponTroop"..index][pos]=hid
		end
	end
end
--异星武器某个任务可以设置的英雄
function heroVoApi:getAlienWeaponCanSetHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["alienWeaponTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

--异星武器某个任务最大战力推荐英雄时可以设置的英雄
function heroVoApi:getAlienWeaponCanSetBestHeroList(heroList,index)
	if heroList then
		for i=1,3 do
			if index~=i then
				for k,v in pairs(self["alienWeaponTroop"..i]) do
					for m,n in pairs(heroList) do
						if v~=0 and n.hid and v==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	return heroList
end
--清空异星武器某个任务的英雄设置
function heroVoApi:deleteAlienWeaponTroopsByIndex(index,pos)
	if index then
		if pos and self["alienWeaponTroop"..index] then
			self["alienWeaponTroop"..index][pos]=0
		else
			self["alienWeaponTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空异星武器护航英雄设置
function heroVoApi:clearAlienWeaponTroops()
    self.alienWeaponTroop1={0,0,0,0,0,0}
    self.alienWeaponTroop2={0,0,0,0,0,0}
    self.alienWeaponTroop3={0,0,0,0,0,0}
end
----------以上异星武器护航任务英雄信息----------

----------以下异星武器掠夺将领----------
--清空英雄设置
function heroVoApi:clearAlienWeaponRobTroops()
	self.alienWeaponRobTroop={0,0,0,0,0,0}
end
--英雄信息
function heroVoApi:getAlienWeaponRobHeroList()
	if self.alienWeaponRobTroop then
		return self.alienWeaponRobTroop
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setAlienWeaponRobHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.alienWeaponRobTroop[k]=v
			else
				self.alienWeaponRobTroop[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setAlienWeaponRobHeroByPos(pos,hid)
	if pos and self.alienWeaponRobTroop then
		self.alienWeaponRobTroop[pos]=hid
	else
		self.alienWeaponRobTroop={0,0,0,0,0,0}
	end
end
----------以上异星武器掠夺将领----------

----------以下异星武器探索将领----------
--清空英雄设置
function heroVoApi:clearAlienWeaponExploreTroops()
	self.alienWeaponExploreTroop={0,0,0,0,0,0}
end
--英雄信息
function heroVoApi:getAlienWeaponExploreHeroList()
	if self.alienWeaponExploreTroop then
		return self.alienWeaponExploreTroop
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setAlienWeaponExploreHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.alienWeaponExploreTroop[k]=v
			else
				self.alienWeaponExploreTroop[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setAlienWeaponExploreHeroByPos(pos,hid)
	if pos and self.alienWeaponExploreTroop then
		self.alienWeaponExploreTroop[pos]=hid
	else
		self.alienWeaponExploreTroop={0,0,0,0,0,0}
	end
end
----------以上异星武器探索将领----------

function heroVoApi:getFightingByHeros(heroId)
	if heroId ~= nil then
        local heroVo = self:getHeroByHid(heroId)
        local heroCfg = heroListCfg[heroId]
        if heroVo and heroCfg then
            local Attr=0
            for k,v in pairs(heroCfg.heroAtt) do
                Attr=Attr + heroVo.productOrder * v[1] + heroVo.level * v[2]
            end
            Attr=Attr*10
             
            local skill={}
            for k1,v1 in pairs(heroVo.skill) do
                if v1 > 0 then
                    skill[k1] = v1
                end
            end

            for k2,v2 in pairs(heroVo.honorSkill) do
                if v2 and v2[2] and v2[2]> 0 then
                    skill[v2[1]] = v2[2]
                end
            end

            --将领装备
            if base.he == 1 then
                local hequipVo = heroEquipVoApi:getEquipVo(heroId)
            	local eattrs={}
                for i=1,6 do
                    local sid = "e"..i
                    local upgrade=equipCfg[heroId][sid].upgrade.att
                    local grow=equipCfg[heroId][sid].grow.att
                    local awaken=equipCfg[heroId][sid].awaken.att
                    local qlevel=1
                    local plevel=1
                    local alevel=0
                    if hequipVo and hequipVo.eList and hequipVo.eList[sid] then
                        qlevel = hequipVo.eList[sid][1]
                        plevel = hequipVo.eList[sid][2]
                        alevel = hequipVo.eList[sid][3]
                    end
                    for k,v in pairs (grow)  do
                        eattrs[k]=(eattrs[k] or 0) +v*qlevel
                    end 
                    for k,v in pairs (upgrade)  do
                        eattrs[k]=(eattrs[k] or 0) +v*plevel
                    end 
                    for k,v in pairs (awaken)  do
                        eattrs[k]=(eattrs[k] or 0) +v*alevel
                    end
                end

                local point=0
                for k,v in pairs(eattrs)  do
                    if k=='first' and  k=='antifirst'  then
                        point=point+v*4.5
                    else
                        point=point+v*10
                    end
                end
                Attr=Attr+point
            end

            for sk2,sv2 in pairs(skill) do
                if sv2 >0 then
                    local skillCfg =heroSkillCfg[sk2]
                    Attr=Attr+(tonumber(skillCfg.skillPower)*sv2)
                end
            end
            return Attr
        end
    end
    return 0
end

--得到将领的最大品阶
function heroVoApi:getHeroMaxQuality()
	local maxQuality
	if heroVoApi:heroHonorIsOpen() then
		maxQuality = heroFeatCfg.fusionLimit + 1
	else
		maxQuality = math.min(playerVoApi:getMaxLvByKey("unlockThroughLevel"),4)
	end
	return maxQuality
end

--得到将领可升级到的最大等级
function heroVoApi:getHeroMaxLevel()
	local maxQuality = self:getHeroMaxProduct()
	local maxLv
	if maxQuality > SizeOfTable(heroCfg.heroLevel) then
		maxLv = heroCfg.heroLevel[SizeOfTable(heroCfg.heroLevel)]
	else
		maxLv = heroCfg.heroLevel[maxQuality]
	end
	return maxLv
end
----------以下群雄争霸英雄信息----------
--某一场英雄信息
function heroVoApi:getServerWarLocalHeroList(index)
	if index and self["serverWarLocalTroop"..index] then
		return self["serverWarLocalTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--某一场设置英雄
function heroVoApi:setServerWarLocalHeroList(index,heroList)
	if index then
		self["serverWarLocalTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["serverWarLocalTroop"..index][k]=v
				end
			end
		end
	end
end
--某一场设置英雄
function heroVoApi:setServerWarLocalHeroByIndex(index,pos,hid)
	if index then
		if pos and self["serverWarLocalTroop"..index] then
			self["serverWarLocalTroop"..index][pos]=hid
		end
	end
end
--某一场可以设置的英雄
function heroVoApi:getServerWarLocalCanSetHeroList(type)
	local heroList=self:getSelectHeroList()
	local selectId=type-23 --当前部队id
	for i=1,3 do
		if i~=selectId then
			for k,v in pairs(self["serverWarLocalTroop"..i]) do
				for m,n in pairs(heroList) do
					if v~=0 and n.hid and v==n.hid then
						table.remove(heroList,m)
					end
				end
			end
		end
	end
	return heroList
end

--某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getServerWarLocalCanSetBestHeroList(heroList,index)
	if heroList then
		for i=1,3 do
			if index~=i then
				for k,v in pairs(self["serverWarLocalTroop"..i]) do
					for m,n in pairs(heroList) do
						if v~=0 and n.hid and v==n.hid then
							table.remove(heroList,m)
						end
					end
				end
			end
		end
	end
	return heroList
end
--清空某一场的英雄设置
function heroVoApi:deleteServerWarLocalTroopsByIndex(index,pos)
	if index then
		if pos and self["serverWarLocalTroop"..index] then
			self["serverWarLocalTroop"..index][pos]=0
		else
			self["serverWarLocalTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空英雄设置
function heroVoApi:clearServerWarLocalTroops()
    self.serverWarLocalTroop1={0,0,0,0,0,0}
    self.serverWarLocalTroop2={0,0,0,0,0,0}
    self.serverWarLocalTroop3={0,0,0,0,0,0}
end


--某一场英雄现状信息
function heroVoApi:getServerWarLocalCurHeroList(index)
	if index and self["serverWarLocalCurTroop"..index] then
		return self["serverWarLocalCurTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--某一场设置现状英雄
function heroVoApi:setServerWarLocalCurHeroList(index,heroList)
	if index then
		self["serverWarLocalCurTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["serverWarLocalCurTroop"..index][k]=v
				end
			end
		end
	end
end
--某一场设置现状英雄
function heroVoApi:setServerWarLocalCurHeroByIndex(index,pos,hid)
	if index then
		if pos and self["serverWarLocalCurTroop"..index] then
			self["serverWarLocalCurTroop"..index][pos]=hid
		end
	end
end
--某一场可以设置的现状英雄
function heroVoApi:getServerWarLocalCanSetCurHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["serverWarLocalCurTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

--清空某一场的现状英雄设置
function heroVoApi:deleteServerWarLocalCurTroopsByIndex(index,pos)
	if index then
		if pos and self["serverWarLocalCurTroop"..index] then
			self["serverWarLocalCurTroop"..index][pos]=0
		else
			self["serverWarLocalCurTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空现状英雄设置
function heroVoApi:clearServerWarLocalCurTroops()
    self.serverWarLocalCurTroop1={0,0,0,0,0,0}
    self.serverWarLocalCurTroop2={0,0,0,0,0,0}
    self.serverWarLocalCurTroop3={0,0,0,0,0,0}
end

----------以上群雄争霸英雄信息----------

----------以下巅峰竞技场防守将领----------
--清空英雄设置
function heroVoApi:clearPeakArenaDefenseHeros()
	self.peakArenaDefenseHero={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getPeakArenaDefenseHeroList()
	if self.peakArenaDefenseHero then
		return self.peakArenaDefenseHero
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setPeakArenaDefenseHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.peakArenaDefenseHero[k]=v
			else
				self.peakArenaDefenseHero[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setPeakArenaDefenseHeroByPos(pos,hid)
	if pos and self.peakArenaDefenseHero then
		self.peakArenaDefenseHero[pos]=hid
	else
		self.peakArenaDefenseHero={0,0,0,0,0,0}
	end
end
----------以上巅峰竞技场防守将领----------

----------以下巅峰竞技场进攻将领----------
--清空英雄设置
function heroVoApi:clearPeakArenaAttackHeros()
	self.peakArenaAttackHero={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getPeakArenaAttackHeroList()
	if self.peakArenaAttackHero then
		return self.peakArenaAttackHero
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setPeakArenaAttackHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.peakArenaAttackHero[k]=v
			else
				self.peakArenaAttackHero[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setPeakArenaAttackHeroByPos(pos,hid)
	if pos and self.peakArenaAttackHero then
		self.peakArenaAttackHero[pos]=hid
	else
		self.peakArenaAttackHero={0,0,0,0,0,0}
	end
end
----------以上巅峰竞技场进攻将领----------

----------以下远洋出征报名将领----------
--清空英雄设置
function heroVoApi:clearOceanExpeditionHeros()
	self.oceanExpeditionHeros={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getOceanExpeditionHeroList()
	if self.oceanExpeditionHeros then
		return self.oceanExpeditionHeros
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setOceanExpeditionHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.oceanExpeditionHeros[k]=v
			else
				self.oceanExpeditionHeros[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setOceanExpeditionHeroByPos(pos,hid)
	if pos and self.oceanExpeditionHeros then
		self.oceanExpeditionHeros[pos]=hid
	else
		self.oceanExpeditionHeros={0,0,0,0,0,0}
	end
end
----------以上远洋出征报名将领----------

----------以下徽章副本报名将领----------
--清空英雄设置
function heroVoApi:clearMedalHeros()
	self.medalHeros={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getMedalHeroList()
	if self.medalHeros then
		return self.medalHeros
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setMedalHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.medalHeros[k]=v
			else
				self.medalHeros[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setMedalByPos(pos,hid)
	if pos and self.medalHeros then
		self.medalHeros[pos]=hid
	else
		self.medalHeros={0,0,0,0,0,0}
	end
end

function heroVoApi:setAcMedalByPos(pos,hid)
	if pos and self.acMedalTroops then
		self.acMedalTroops[pos]=hid
	else
		self.acMedalTroops={0,0,0,0,0,0}
	end
end

function heroVoApi:set4thByPos(pos,hid)
	if pos and self.ac4thHeros then
		self.ac4thHeros[pos]=hid
	else
		self.ac4thHeros={0,0,0,0,0,0}
	end
end
----------以上徽章副本报名将领----------

----------以下伟大航线报名将领----------
--清空英雄设置
function heroVoApi:clearGreatRouteHeros()
	self.greatRouteHeros={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getGreatRouteHeroList()
	if self.greatRouteHeros then
		return self.greatRouteHeros
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setGreatRouteHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.greatRouteHeros[k]=v
			else
				self.greatRouteHeros[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setGreatRouteHeroByPos(pos,hid)
	if pos and self.greatRouteHeros then
		self.greatRouteHeros[pos]=hid
	else
		self.greatRouteHeros={0,0,0,0,0,0}
	end
end

----------以下联合军演防守将领----------
--清空英雄设置
function heroVoApi:clearUnionDrillHeros()
	self.unionDrillDenfenseHero={0,0,0,0,0,0}
end

--英雄信息
function heroVoApi:getUnionDrillHeroList()
	if self.unionDrillDenfenseHero then
		return self.unionDrillDenfenseHero
	end
	return {0,0,0,0,0,0}
end
--设置英雄
function heroVoApi:setUnionDrillHeroList(heroList)
	if heroList then
		for k,v in pairs(heroList) do
			if v and (type(v)=="string" or type(v)=="number") then
				self.unionDrillDenfenseHero[k]=v
			else
				self.unionDrillDenfenseHero[k]=0
			end
		end
	end
end
--某一个位置设置英雄
function heroVoApi:setUnionDrillHeroByPos(pos,hid)
	if pos and self.unionDrillDenfenseHero then
		self.unionDrillDenfenseHero[pos]=hid
	else
		self.unionDrillDenfenseHero={0,0,0,0,0,0}
	end
end
----------以上联合军演防守将领----------

----------以上伟大航线报名将领----------

----------以下平台战英雄信息----------
--平台战某一场英雄信息
function heroVoApi:getPlatWarHeroList(index)
	if index and self["platWarTroop"..index] then
		return self["platWarTroop"..index]
	end
	return {0,0,0,0,0,0}
end
--平台战某一场设置英雄
function heroVoApi:setPlatWarHeroList(index,heroList)
	if index then
		self["platWarTroop"..index]={0,0,0,0,0,0}
		if heroList then
			for k,v in pairs(heroList) do
				if v then
					self["platWarTroop"..index][k]=v
				end
			end
		end
	end
end
--平台战某一场设置英雄
function heroVoApi:setPlatWarHeroByIndex(index,pos,hid)
	if index then
		if pos and self["platWarTroop"..index] then
			self["platWarTroop"..index][pos]=hid
		end
	end
end
--平台战某一场可以设置的英雄
function heroVoApi:getPlatWarCanSetHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["platWarTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

--平台战某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getPlatWarCanSetBestHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		for k,v in pairs(self["platWarTroop"..i]) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end
--清空平台战某一场的英雄设置
function heroVoApi:deletePlatWarTroopsByIndex(index,pos)
	if index then
		if pos and self["platWarTroop"..index] then
			self["platWarTroop"..index][pos]=0
		else
			self["platWarTroop"..index]={0,0,0,0,0,0}
		end
	end
end
--清空平台战英雄设置
function heroVoApi:clearPlatWarTroops()
    self.platWarTroop1={0,0,0,0,0,0}
    self.platWarTroop2={0,0,0,0,0,0}
    self.platWarTroop3={0,0,0,0,0,0}
end
----------以上平台战英雄信息----------

--资源战某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getResWarCanSetBestHeroList()
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		local hTb=heroVoApi:getHeroTroopsByType(G_FIGHT_TYPE_rewourceWar1+i-1)
		for k,v in pairs(hTb) do
			for m,n in pairs(heroList) do
				if v~=0 and n.hid and v==n.hid then
					table.remove(heroList,m)
				end
			end
		end
	end
	return heroList
end

function heroVoApi:getBagNumForItem(item)
	local soulTb= self:getSoulList() or {}
	for k,v in pairs(soulTb) do
		if v.sid==item.key then
			return v.num
		end
	end
	return 0
end


function heroVoApi:setChampionshipWarHeroByPos(pos,hid)
	if pos and self.championshipWarHeroTb then
		self.championshipWarHeroTb[pos]=hid
	else
		self.championshipWarHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setChampionshipWarPersonalHeroByPos(pos,hid)
	if pos and self.championshipWarPersonalHeroTb then
		self.championshipWarPersonalHeroTb[pos]=hid
	else
		self.championshipWarPersonalHeroTb={0,0,0,0,0,0}
	end
end

--设置军团锦标赛军团战将领数据
function heroVoApi:setChampionshipWarHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.championshipWarHeroTb=heroTb
end
--设置军团锦标赛个人战将领数据
function heroVoApi:setChampionshipWarPersonalHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.championshipWarPersonalHeroTb=heroTb
end

--获取军团锦标赛军团战将领数据
function heroVoApi:getChampionshipWarHeroTb()
	return self.championshipWarHeroTb
end

--获取军团锦标赛个人战将领数据
function heroVoApi:getChampionshipWarPersonalHeroTb()
	return self.championshipWarPersonalHeroTb
end

--清除军团锦标赛军团战将领数据
function heroVoApi:clearChampionshipWarHeroTb()
	self.championshipWarHeroTb={0,0,0,0,0,0}
end

--清除军团锦标赛个人战将领数据
function heroVoApi:clearChampionshipWarPersonalHeroTb()
	self.championshipWarPersonalHeroTb={0,0,0,0,0,0}
end


--关卡扫荡
function heroVoApi:setPlayChallengeHeroTbByPos(pos,hid)
	if pos and self.playChallengeHeroTb then
		self.playChallengeHeroTb[pos]=hid
	else
		self.playChallengeHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setPlayChallengeHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.playChallengeHeroTb=heroTb
end

function heroVoApi:getPlayChallengeHeroTb()
	return self.playChallengeHeroTb
end
--剧情副本扫荡
function heroVoApi:setPlayEliteHeroTbByPos(pos,hid)
	if pos and self.playEliteHeroTb then
		self.playEliteHeroTb[pos]=hid
	else
		self.playEliteHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setPlayEliteHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.playEliteHeroTb=heroTb
end

function heroVoApi:getPlayEliteHeroTb()
	return self.playEliteHeroTb
end

--装备探索扫荡
function heroVoApi:setPlayExploreHeroTbByPos(pos,hid)
	if pos and self.playExploreHeroTb then
		self.playExploreHeroTb[pos]=hid
	else
		self.playExploreHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setPlayExploreHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.playExploreHeroTb=heroTb
end

function heroVoApi:getPlayExploreHeroTb()
	return self.playExploreHeroTb
end


--徽章副本扫荡
function heroVoApi:setPlayMedalHeroTbByPos(pos,hid)
	if pos and self.playMedalHeroTb then
		self.playMedalHeroTb[pos]=hid
	else
		self.playMedalHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setPlayMedalHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.playMedalHeroTb=heroTb
end

function heroVoApi:getPlayMedalHeroTb()
	return self.playMedalHeroTb
end

-- 战争指挥部
function heroVoApi:setWarDirectHeroTbByPos(pos,hid)
	if pos and self.warDirectHeroTb then
		self.warDirectHeroTb[pos]=hid
	else
		self.warDirectHeroTb={0,0,0,0,0,0}
	end
end

function heroVoApi:setWarDirectHeroTb(heroTb)
	if heroTb==nil or SizeOfTable(heroTb)==0 then
		heroTb={0,0,0,0,0,0}
	end
	self.warDirectHeroTb=heroTb
end

function heroVoApi:getWarDirectHeroTb()
	return self.warDirectHeroTb
end

function heroVoApi:clearWarDirectHeros()
	self.warDirectHeroTb={0,0,0,0,0,0}
end

function heroVoApi:getHeroTb(tag, type)
	local hVo,productOrder=nil,nil
	if self:isHaveTroops() then
        if self:getTroopsHeroList()[tag]~=nil and self:getTroopsHeroList()[tag]~=0 then
            local hid = self:getTroopsHeroList()[tag]
            if hid and hid~=0 then
                local hidArr=Split(hid,"-")
                if hidArr and hidArr[1] then --and hidArr[2] and hidArr[3] then
                    hid = hidArr[1] --,tonumber(hidArr[2]) or 1,tonumber(hidArr[3]) or 1
                end
                hVo=self:getHeroByHid(hid)
                if type>1000 then
                    hVo = heroVoApi:getHeroDataFromHeroListDisplay(type,hid)
                    if hVo then
                        hVo.hid = hid
                    end
                end
                if hVo then
                    productOrder = hVo.productOrder
                    self:setTroopsByPos(tag,hid,type)
                end
            end
        end
    end
    return hVo,productOrder
end

function heroVoApi:deleteHeroTroopsByPos(pos, battleType)
    self:setHeroTroopsByPos(pos, 0, battleType)
end

function heroVoApi:deleteHeroTroopsByType(battleType)
    for i=1,6 do
    	self:setHeroTroopsByPos(i, 0, battleType)
    end
end

function heroVoApi:setHeroTroopsByPos(pos, hid, battleType)
    if self.otherHeroTroops[battleType]==nil then
        self.otherHeroTroops[battleType]={0, 0, 0, 0, 0, 0}
    end
    if battleType==1 then
    else
    	self.otherHeroTroops[battleType][pos]=hid
    end
end

-- 使用的时候请对照get方法，看对应类型是否处理了
function heroVoApi:setHeroTroopsByType(battleType, hTb)
    if hTb~=nil then
    	if battleType==1 then
    		self:setDefHeroList(hTb)
    	else
	   		self.otherHeroTroops[battleType]=G_clone(hTb)
	   	end

	    -- print("set.......hero", battleType)
	    -- G_dayin(hTb)
	end
end

function heroVoApi:getHeroTroopsByType(battleType)
    --print("get....", battleType)
    --G_dayin(self.otherHeroTroops[battleType] or {0, 0, 0, 0, 0, 0})
    if battleType==1 then
    	return self:getDefHeroList()
    elseif battleType==4 then
    	return self:getAllianceHeroList()
    elseif battleType==5 then
    	return self:getArenaHeroList()
    else
    	return self.otherHeroTroops[battleType] or {0, 0, 0, 0, 0, 0}
    end
end

function heroVoApi:clearOtherHeroTroops(battleType)
    if battleType then
        self.otherHeroTroops[battleType] = {0, 0, 0, 0, 0, 0}
    else
        self.otherHeroTroops = {}
    end
end

function heroVoApi:formatAttValueByType(attType,value,wuNai)
	local bRet, flag = "", false
	if attType=="antifirst" or attType=="first" or attType=="armor" or attType=="arp" or attType=="add" then
		bRet = value/100
		flag = true
	else
		bRet = value
		if wuNai==true then
	    	bRet = bRet.."%%"
	    else
	    	bRet = bRet.."%"
	    end
	end
	return bRet, flag
end

function heroVoApi:showHeroMiniSterDialog(layerNum, tabIndex)
	local function callFun()
		require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterDialog"
		local td = heroMinisterDialog:new(layerNum + 1)
		local tabTb={getlocal("heroMiniSter_tab1"),getlocal("heroMiniSter_tab2"),getlocal("heroMiniSter_tab3"),getlocal("heroMiniSter_tab4")}
		local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("heroMiniSter_title"),true,layerNum+1)
		sceneGame:addChild(dialog, layerNum + 1)
		if tabIndex ~= nil then
			td:tabClick(tabIndex)
		end
	end
	heroMinisterVoApi:getInitData(callFun)
end

function heroVoApi:heroEquipIsOpen()
	local equipOpenLv=base.heroEquipOpenLv or 30
    if playerVoApi:getPlayerLevel()>=equipOpenLv and base.he and base.he==1 then
    	return true
    else
    	return false
    end
end

-- 将领信息
function heroVoApi:showHeroDetailsDialog(layerNum, callBack, heroVo, isDisplay)
	require "luascript/script/game/scene/gamedialog/heroDialog/heroDetailsDialog"

	local tabTb={getlocal("world_scene_info"), getlocal("mergeShop_superequip"), getlocal("hero_honor_doHonor")}
	if isDisplay then
		tabTb={getlocal("world_scene_info")}
	end
	local td=heroDetailsDialog:new(heroVo, isDisplay, callBack)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("heroInfo"),true,layerNum)
	sceneGame:addChild(dialog, layerNum+1)
end

-- 将领招募
function heroVoApi:showHeroGetDialog(layerNum,gotoIdx,callBack)
	require "luascript/script/game/scene/gamedialog/heroDialog/heroGetDialog"

	local tabTb={getlocal("newUI_hero_get_tab1"), getlocal("newUI_hero_get_tab2"), getlocal("newUI_hero_get_tab3")}
	local td=heroGetDialog:new(gotoIdx, callBack)
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("heroMiniSter_lb12"),true,layerNum)
	sceneGame:addChild(dialog, layerNum)
end

-- 将领图鉴小面板
function heroVoApi:showHeroBookDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/heroDialog/heroBookListSD"
    local td = heroBookListSD:new()
    td:init(layerNum, parent)
end

function heroVoApi:getHeroListCfg(heroKey)
	if heroKey then
		return heroListCfg[heroKey]
	else
		return heroListCfg
	end
end

function heroVoApi:getHeroVoForBest(heroKey)
	local bRet = nil
	local cfg = G_clone(self:getHeroListCfg(heroKey))
	if cfg then
		bRet = {}
		bRet.hid = heroKey
		bRet.productOrder = self:getHeroMaxProduct()
		bRet.level = self:getHeroMaxLevel()

		bRet.honorSkill = {}

		bRet.skill = {}
		for k, v in pairs(cfg.skills) do
			bRet.skill[v[1]] = v[2][#v[2]]
		end
		
		bRet.points = 0
		bRet.realiseNum = 0
		bRet.taskProceed = 0
		bRet.sortId = cfg.sortId
	end
	return bRet
end

-- 获取将领列表
function heroVoApi:getHeroListByQuality(quality)
	local bRet = {}
	for k, v in pairs(self:getHeroListCfg()) do
		if v.quality == quality or quality==nil then
			table.insert(bRet, k)
		end
	end
	local function sortFunc(a, b)
		if a and b then
			local aCfg = self:getHeroListCfg(a)
			local bCfg = self:getHeroListCfg(b)
			if aCfg and bCfg and aCfg.sortId and bCfg.sortId then
				return aCfg.sortId > bCfg.sortId
			else
				return false
			end
		else
			return false
		end
	end
	table.sort(bRet, sortFunc)
	return bRet
end

-- 获取将领普通技能描述
function heroVoApi:getHeroSkillDescStr(sid,heroVo,hVoForDisplay)
	local lvStr,value,isMax,skillLv,newSid = self:getHeroSkillLvAndValue(heroVo.hid, sid, heroVo.productOrder, nil, nil, nil, hVoForDisplay)
	local attName, attValue = self:getSkillAttNameAndValue(newSid, skillLv, true)
	local params = type(attValue) == "table" and attValue or {attValue}
	return getlocal(heroSkillCfg[sid].des,params)
end

-- 获取将领授勋技能描述
function heroVoApi:getHeroHonorSkillDescStr(sid,heroVo)
	local lvStr,value,isMax,skillLv = self:getHeroHonorSkillLvAndValue(heroVo.hid, sid, heroVo.productOrder)
	local attName, attValue = self:getSkillAttNameAndValue(sid, skillLv, true)
	local params = type(attValue) == "table" and attValue or {attValue}
	return getlocal(heroSkillCfg[sid].des,params)
end

-- 活动展示将领信息，只需要基本数据(不需要授勋等模块加成)
function heroVoApi:getSkillLvAndValueForDisplay(hid,sid,productOrder)

	local skillsCfg={}
	for k,v in pairs(heroListCfg[hid].skills) do
		if v[1]==sid then
			skillsCfg=v
			break
		end
	end
	local level = 0
	local lvStr = G_LV()..level.."/"..skillsCfg[2][productOrder]
	if level==0 then
		level=1
		lvStr=G_LV()..level
	end

	local value=1*heroSkillCfg[sid].attValuePerLv*100
	local valueStr=heroVoApi:formatAttValueByType(heroSkillCfg[sid].attType,value,true)

	return lvStr,valueStr
end

-- 获取技能属性和数值
function heroVoApi:getSkillAttNameAndValue(sid, lv, wuNai)
	local bRetName, bRetValue = nil, nil
	local cfg = heroSkillCfg[sid]
	local skillLv = lv or 0
	if cfg.attType2 then
		bRetName, bRetValue = {}, {}
		for k, v in pairs(cfg.attType2) do
			bRetName[k] = G_getBuffNameById(G_getFleetBuffIndexByKey(v))
			bRetValue[k] = self:formatAttValueByType(v,skillLv * cfg.attValuePerLv2[k] * 100, wuNai)
		end
	else
		bRetName = getlocal("effect")
		bRetValue = self:formatAttValueByType(cfg.attType,skillLv * cfg.attValuePerLv * 100, wuNai)
	end
	return bRetName, bRetValue
end

function heroVoApi:getSkillDescStr(sid, param)
	return getlocal(heroSkillCfg[sid].des,{param})
end


--跨服军演某一场最大战力推荐英雄时可以设置的英雄
function heroVoApi:getCrossDrillCanSetBestHeroList(battleType)
	local heroList=self:getSelectHeroList()
	for i=1,3 do
		if battleType ~= G_FIGHT_TYPE_crossDrill1+i-1 then
			local hTb=heroVoApi:getHeroTroopsByType(G_FIGHT_TYPE_crossDrill1+i-1)
			for k,v in pairs(hTb) do
				for m,n in pairs(heroList) do
					if v~=0 and n.hid and v==n.hid then
						table.remove(heroList,m)
					end
				end
			end
		end
	end
	return heroList
end

function heroVoApi:setHeroListForDisplay(tType, heroList)
	self.heroListForDisplay[tType] = heroList
end

function heroVoApi:getHeroListForDisplay(tType)
	return self.heroListForDisplay[tType]
end

-- 获取别人的将领列表，临时使用
function heroVoApi:getHeroDataFromHeroListDisplay(tType,hid)
	if self.heroListForDisplay and self.heroListForDisplay[tType] then
		local hVo = nil
		if self.heroListForDisplay[tType][hid] then
			hVo = {}
			hVo.hid = hid
			hVo.level = self.heroListForDisplay[tType][hid][1]
			hVo.productOrder = self.heroListForDisplay[tType][hid][2]
		end
		return hVo
	end
end

function heroVoApi:getHeroIcon2(id,productOrder,parent,ttype,heroVo,hideLv, isShowTipsVo, cb, layerNum)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImageNoPressed.plist")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")

	if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
	
	local hid=nil
	local bkgSp=nil

	if id then
		local hType=string.sub(id,1,1)
		if hType and hType=="s" then
			hid=heroCfg.soul2hero[id]
		else
			hid=id
		end
	end
	if cb == nil then
		cb = function ()
			
		end
	end
	if hid and hid~=0 and hid~="" then
		local heroId = tonumber(RemoveFirstChar(hid))
		if productOrder then
			local pNum=productOrder==0 and 1 or productOrder
			local heroBkgStr="troops_heroBkg"..pNum..".png"
			if heroId > 100 then
                heroBkgStr="troops_heroBkg_"..pNum..".png"
			end
			bkgSp=G_addSp(parent, ccp(0,0), heroBkgStr, {anchorCcp=ccp(0.5,0.5),callFun=cb,touchNum=2,layerNum=layerNum})
		end

		local icon = CCSprite:createWithSpriteFrameName(heroListCfg[hid].heroIcon)
		if icon==nil then
			icon=CCSprite:createWithSpriteFrameName("blackHero.png")
		end
		icon:setAnchorPoint(ccp(0.5,0.5))
		icon:setPosition(G_getW(bkgSp)*0.5, G_getH(bkgSp)-68)
		icon:setScale(0.62)
		bkgSp:addChild(icon)

		if isShowTipsVo and self:isShowNewTips(isShowTipsVo) then
			G_addSp(icon, ccp(G_getW(icon)-5, G_getH(icon)-5), "IconTip.png", {anchorCcp=ccp(1,1), scale=2})
		end

		local star=self:getHeroStars(productOrder)
		if star and star>0 then
			local posTb={ccp(25+10,55-10),ccp(49+10,46-10),ccp(72+10,38-10),ccp(96+10,46-10),ccp(120+10,55-10)}
			local len=star<5 and star or 5
			for i=1,len do
				G_addSp(bkgSp, posTb[i], "StarIcon.png", {anchorCcp=ccp(0.5,0.5), scale=0.66})
			end
			if(star>5)then
				G_addSp(bkgSp, posTb[3], "heroStar.png", {anchorCcp=ccp(0.5,0.5), scale=0.66})
			else
				for i=star+1,5 do
					G_addSp(bkgSp, posTb[i], "starIconEmpty.png", {anchorCcp=ccp(0.5,0.5), scale=0.66})
				end
			end

			local level = 1
		    local hVo = heroVo or heroVoApi:getHeroByHid(hid)
		    if ttype and ttype>1000 then
		        hVo = heroVoApi:getHeroDataFromHeroListDisplay(ttype,hid)
		    end
		    if hVo and hVo.level then
		        level = hVo.level
		    end
		    if hideLv==nil then
	    		G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5,50), "LV."..level, 18, {anchorCcp=ccp(0.5,0)})
	    	end
		end

		G_addWrapLb(bkgSp, ccp(G_getW(bkgSp)*0.5,72), heroVoApi:getHeroName(hid), G_getLS(20,16), 160, {anchorCcp=ccp(0.5,0), lbType="center", childNum=2})--, fColor=heroVoApi:getHeroColor(productOrder)})

	end

	if heroVo then
		return bkgSp
	end

	-- 显示将领副官标记
	local showAjt = true
	if hotherData and hotherData.showAjt~=nil then
		showAjt = hotherData.showAjt
	end
	if (isShowStar==true or showAjt==true) and base.adjSwitch==1 and productOrder and tonumber(productOrder)>=3 then --三阶及以上的将领会解锁副官功能故显示将领副官的图标
		if showAjt == true then
			local adjutants = {} --副官数据
			if hotherData and hotherData.adjutants then
				adjutants = hotherData.adjutants
			else
				local default = true
				if hotherData and hotherData.isDefault~=nil then
					default = hotherData.isDefault
				end
				if default == true then --默认取自己将领的副官数据
					local ajtTb = heroAdjutantVoApi:getAdjutant(id) or {}
					for k,v in pairs(ajtTb) do
						if v[3] and v[4] then
							table.insert(adjutants, {v[3],tonumber(v[4])})
						end
					end
				end
			end
			if SizeOfTable(adjutants)>0 then
				local adjutantCfg = heroAdjutantVoApi:getAdjutantCfg()
				local ajtCount,ajtSpaceX = SizeOfTable(adjutants),2
				local iconWidth = 24
				local firstPosX = 134/2-(ajtCount*iconWidth+(ajtCount-1)*ajtSpaceX)/2
				local ajtcfg = adjutantCfg.adjutantList

				local posTb={ccp(7,175), ccp(7,130), ccp(135,175), ccp(135,130),}

				for k, v in pairs(adjutants) do
					if v and v[1] and v[2] then
						local cfg = ajtcfg[v[1]]
						local pic = "adj_hero_cap"..cfg.quality..".png"
						--副官图标
						local pointSp =CCSprite:createWithSpriteFrameName(pic)
						pointSp:setAnchorPoint(ccp(0,0.5))
						pointSp:setPosition(firstPosX+(k-1)*(iconWidth+ajtSpaceX)+15,G_getH(bkgSp)-7)
						bkgSp:addChild(pointSp)
					end
				end
			end
		end
	end
	return bkgSp
end


function heroVoApi:isShowNewTips(heroVo)
	local t1=self:isShowNewTipsTab(0, heroVo)
	local t2=self:isShowNewTipsTab(1, heroVo)
	local t3=self:isShowNewTipsTab(2, heroVo)
	return t1 or t2 or t3
end

function heroVoApi:isShowNewTipsTab(tabIdx, heroVo)
	if tabIdx==0 and (heroVoApi:checkIfSkillCanUpByHid(heroVo.hid) == true or heroVoApi:checkHeroCanUpgrade(heroVo.hid)==true) then
		return true
	elseif tabIdx==1 and base.he and base.he==1 and (heroEquipVoApi:checkIfCanUpOrJinjieByHid(heroVo.hid,heroVo.productOrder)==true or heroEquipVoApi:checkIfCanAwakenByHid(heroVo.hid,heroVo.productOrder)==true) then
		return true
	elseif tabIdx==2 and self:checkCanHonor(heroVo) == true  then
		return true
	else
		return false
	end
end

function heroVoApi:getHeroCfgQuality(hid)
	local cfg = self:getHeroListCfg(hid)
	return cfg.quality
end

function heroVoApi:getHeroLevel(hid)
	local vo = self:getHeroByHid(hid)
	if vo and vo.level then
		return vo.level
	end
	return 1
end

function heroVoApi:showTotalDialog(layerNum)
    local function showDialog()
    	require "luascript/script/game/scene/gamedialog/heroDialog/heroManagerDialog"
	    local td=heroManagerDialog:new()
	    local tbArr={getlocal("newUI_hero_manager_tab1"),getlocal("newUI_hero_manager_tab2")}
	    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroManage"),true,layerNum)
	    sceneGame:addChild(dialog,layerNum)
    end
    if self.needRepairSkill == true then
    	self:repairHeroSkillData(showDialog)
    else
    	showDialog()
    end
end

-- 修复将领技能数据缺失bug
function heroVoApi:repairHeroSkillData(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self.needRepairSkill = false
			if callback then
				callback()
			end
		end
	end
	socketHelper:heroSkillRepair(requestCallBack)
end

--通用的设置部队时可以设置的英雄
function heroVoApi:getOtherCanSetBestHeroList(battleType,firstTroopType,len,isSelect)
	local heroList=self:getCanUseHeroList(isSelect)
	for i=1,len,1 do
		if battleType ~= firstTroopType+i-1 then
			local hTb=self:getHeroTroopsByType(firstTroopType+i-1)
			for k,v in pairs(hTb) do
				for m,n in pairs(heroList) do
					if v~=0 and n.hid and v==n.hid then
						table.remove(heroList,m)
					end
				end
			end
		end
	end
	return heroList
end

function heroVoApi:getCanUseHeroList(isSelect)
	-- 所有将领
	local hTb = G_clone(self.heroList)
	-- 过滤掉已出征的将领
	for k,v in pairs(self:allAtkHero()) do
    	for i,j in pairs(hTb) do
    		if v==j.hid then
    			table.remove(hTb,i)
    			break
    		end
    	end
    end
	-- 点击选择将领时，需要过滤，最大战力推荐将领不需要过滤
	if isSelect == true then
		-- 过滤当前已选择的临时将领
		for k,v in pairs(self.troopsTb) do
			for i,j in pairs(hTb) do
				if v==j.hid then
					table.remove(hTb,i)
					break
				elseif v and type(v)=="string" then
					local hidArr=Split(v,"-")
					if hidArr and hidArr[1] then
						if hidArr[1]==j.hid then
							table.remove(hTb,i)
							break
						end
					end
				end
			end
		end
	end
    return hTb
end

--判断将领是否有增加带兵量的技能，并返回增加的带兵量
function heroVoApi:isHeroHasAddTroopsSkill(hid, tankId)
	local heroVo = heroVoApi:getHeroByHid(hid)
	local addTroops = 0
	if heroVo and heroVo.skill and next(heroVo.skill) then
		local sId, sLv
		for k, v in pairs(heroVo.skill) do
			if heroSkillCfg[k] and heroSkillCfg[k].conditionType == 57 then
				sId, sLv = k, v
				do break end
			end
		end
		if sId and tonumber(sLv or 0) > 0 then
			local awakenSid
			local awakenLv = heroEquipVoApi:getAwakenLevelByEidAndIndex(hid, "e1")
			if equipCfg[hid]["e1"].awaken.skill and awakenLv > 0 then
				local awakenSkill = equipCfg[hid]["e1"].awaken.skill
				if awakenSkill[sId] then
					awakenSid = awakenSkill[sId]
				else
					for k, v in pairs(awakenSkill) do
						if v == sId then
							awakenSid = sId
						end
					end
				end
			end

			local isAwaken = false
			if awakenLv > 0 and awakenSid then
				isAwaken = true
			end
			local _, _, _, _, _, sv = heroVoApi:getHeroSkillLvAndValue(hid, awakenSid or sId, heroVo.productOrder, isAwaken, nil, sLv)
			addTroops = addTroops + (sv or 0)
			-- 9级船额外增加带兵量
			-- tankId = tonumber(tankId) or tonumber(RemoveFirstChar(tankId))
			-- if tankCfg[tankId] and tankCfg[tankId].tankLevel == 9 then
			-- 	addTroops = addTroops + (sv[2] or 0)
			-- end
		end
	end
	
	if heroVo and heroVo.honorSkill and next(heroVo.honorSkill) then
		for k, v in pairs(heroVo.honorSkill) do
			if heroSkillCfg[v[1]].attType and (heroSkillCfg[v[1]].attType == "add" or heroSkillCfg[v[1]].attType[1] == "add") then
				local _, _, _, _, sv = heroVoApi:getHeroHonorSkillLvAndValue(hid,v[1],heroVo.productOrder,v[2])
				addTroops = addTroops + (sv or 0)
				-- if tankCfg[tankId] and tankCfg[tankId].tankLevel == 9 then
				-- 	addTroops = addTroops + (sv[2] or 0)
				-- end
			end
		end
	end

	if addTroops > 0 then
		return true, addTroops
	else
		return false
	end

end

--将领上阵后增加的带兵量
function heroVoApi:getHeroAddTroops(heroTb, tankTb)
	local tb = {0, 0, 0, 0, 0, 0}
	if type(heroTb) ~= "table" or not next(heroTb) then
		return tb
	end
	for k, hid in pairs(heroTb) do
		if hid and tankTb and tankTb[k] and tankTb[k][1] and tankTb[k][2] and tonumber(tankTb[k][2]) > 0 then
			local ret, add = heroVoApi:isHeroHasAddTroopsSkill(hid, tankTb[k][1])
			if ret and add and tonumber(add) > 0 then
				tb[k] = add
			end
		end
	end
	return tb
end

-- 检查将领是否增加带兵量，修改舰队数量
function heroVoApi:checkHeroAddTroopNum(troopType, tempTab, id1, id2)

	-- 检查当前最大带兵量
    local maxTroopsNum = playerVoApi:getTotalTroops(troopType)
    local leftFleetTb = G_clone(tankVoApi:getAllTanks())
    leftFleetTb = tankVoApi:getCanUseTroop(troopType, leftFleetTb)
    for k, v in pairs(tempTab) do
        if leftFleetTb[v[1]] then
            leftFleetTb[v[1]][1] = leftFleetTb[v[1]][1] - maxTroopsNum
        end
    end

    -- 检车是否有增加带兵量的将领
    local heroTb = heroVoApi:getTroopsHeroList()
    local idTb = {}
	if id1 then
		table.insert(idTb, id1)
	end
	if id2 then
		table.insert(idTb, id2)
	end
    for k, v in pairs(idTb) do
        local tid = tempTab[v][1]
        local num = tempTab[v][2]
        if tid ~= nil and num ~= nil and num > 0 then
            local newNum = math.min(maxTroopsNum, num)
            if newNum >= maxTroopsNum then
                local ret, add = heroVoApi:isHeroHasAddTroopsSkill(heroTb[v], tid)
                if ret == true and add and tonumber(add) > 0 then
                    local addNum = tonumber(add)
                    if leftFleetTb[tid] and leftFleetTb[tid][1] then
                        addNum = math.min(addNum, leftFleetTb[tid][1])
                    end
                    newNum = newNum + addNum
                end
            end
            tempTab[v][2] = newNum
        end
    end
	return tempTab
end