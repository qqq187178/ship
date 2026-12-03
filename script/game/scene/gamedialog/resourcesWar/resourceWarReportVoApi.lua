resourceWarReportVoApi={
	reportList={},
}

function resourceWarReportVoApi:getReportList()
	return self.reportList
end

function resourceWarReportVoApi:getReportVo(rid)
	return self.reportList[rid]
end

function resourceWarReportVoApi:setIsRead(rid)
	local isSame=self.reportList[rid].isRead==1
	self.reportList[rid].isRead=1
	return isSame
end

function resourceWarReportVoApi:addReportVo(report)
	local rid=report[1]
	local content=report[8]
	local rewards=content.rewards
	local type=tonumber(report[4])
	local isVictory=tonumber(report[5])
	local mapIdx=tonumber(report[6])
	local cellIdx=tonumber(report[7])
	local hNum,lNum,cellCfg=resourcesWarVoApi:getCellIdByIdx(mapIdx, cellIdx)
	local posStr=getlocal("resourceWar_res_lb1", {mapIdx, hNum, lNum})

	local group=resourcesWarVoApi:getVo().group
	local cfg=resourceFightCfg.cellList[group][cellCfg[1]][cellCfg[2]]
	local npcName=getlocal("resourceWar_npc_name"..cfg.quality)
	local npcFc=cfg.fightPower

	local lostShip={
		attackerLost={},
		defenderLost={},
		attackerTotal={},
		defenderTotal={}
	}
	local report={}
	local accessory={}
	local hero={{{},0},{{},0}}
	local superEquip={0,0}
	local attackerPic,defenserPic,userinfo
	local dmginfo--双方的战损
	local armor--双方的海兵方阵信息
	local alienWeapon--双方的异星武器信息
	local plane
    if content then
    	if content.destroy then
        	local lostShipTab=content.destroy
			--战斗损失
			
			if lostShipTab then
				local attackerLost=lostShipTab.attacker
				local defenderLost=lostShipTab.defenser
				if attackerLost then
					lostShip.attackerLost=FormatItem({o=attackerLost},false)
				end
				if defenderLost then
					lostShip.defenderLost=FormatItem({o=defenderLost},false)
				end
			end
		end
		if content.tank then
			local tankTotal =content.tank
			    if tankTotal then
			        local attackerTotal = tankTotal.a
			        local defenderTotal = tankTotal.d
			        if attackerTotal then
			        	lostShip.attackerTotal =FormatItem({o=attackerTotal},false)
			        end
			        if defenderTotal then
			        	lostShip.defenderTotal =FormatItem({o=defenderTotal},false)
			        end
			    end
		end
		if content.report then
			report=content.report
		end
		if content.aey then
			accessory=content.aey
		end
		if content.hh then
			hero=content.hh
		end
		if content.equip then
			superEquip=content.equip
		end
		
		if content.info then
			userinfo=content.info
		end
		if content.attackerPic then
			attackerPic=content.attackerPic
		end
		if content.defenserPic then
			defenserPic=content.defenserPic
		end
		if content.dmginfo then
			dmginfo=content.dmginfo
		end
		if content.armor then
			armor=content.armor
		end
		if content.alienWeapon then
			alienWeapon=content.alienWeapon
		end
		if content.plane then
			plane=content.plane
		end
	end

	local function getVo()
		local vo = {}
		vo.rid=rid
		vo.type=type
		vo.isVictory=isVictory
		vo.rewards=rewards
		vo.posStr=posStr
		vo.report=report or {}
		vo.accessory=accessory or {}
		vo.hero=hero or {{{},0},{{},0}}
		vo.lostShip=lostShip or {}
		vo.initReport=true
		vo.superEquip=superEquip
		vo.dmginfo=dmginfo
		vo.armor=armor
        vo.alienWeapon=alienWeapon
        vo.plane=plane

        -- vo.grade = vo.grade or 0
        vo.rank = vo.rank or 0
        vo.rankChange = vo.rankChange or 0

        if vo.type==2 then
        	local attName=userinfo.attackerName
        	userinfo.attackerName=userinfo.defenserName
        	userinfo.defenserName=attName
        end

        local leftUser = {userinfo.attackerVip,userinfo.attackerFc,userinfo.attackerLevel,userinfo.AAName}
        local rightUser = {userinfo.defenserVip,userinfo.defenserFc,userinfo.defenserLevel,userinfo.DAName}

        local function checkNpc(type)
        	local list= type=="att" and leftUser or rightUser
        	local userName=type=="att" and userinfo.attackerName or userinfo.defenserName
        	if userName=="npc" then
        		list[1]=0
        		list[2]=npcFc
        		list[3]=100
        		list[4]=""
        		if type=="att" then
        			userinfo.attackerName=npcName
        			userinfo["attackerPic"]=userinfo["defenserPic"]
        		else
        			userinfo.defenserName=npcName
        			userinfo["defenserPic"]=userinfo["attackerPic"]
        		end
        	end
        	return list
        end
        leftUser=checkNpc("att")
        rightUser=checkNpc("def")

        vo.userinfo = {leftUser,rightUser}
        vo.attackerPic = userinfo.attackerPic
		vo.defenserPic = userinfo.defenserPic
		if vo.name==nil then
			vo.name = userinfo.attackerName
		end
		if vo.enemyName==nil then
			vo.enemyName = userinfo.defenserName
		end
		vo.isPeakArena = true
		return vo
	end

	self.reportList[rid]=getVo()
	return self.reportList[rid]
end