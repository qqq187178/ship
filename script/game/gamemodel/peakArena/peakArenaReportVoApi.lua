-- 巅峰竞技场 战报api
peakArenaReportVoApi={
	reportList={},
	flag=-1,
	totalNum=0,
	unreadNum=0,
	maxNum=50,
}

function peakArenaReportVoApi:clear()
	self:deleteAll()
	self.flag=-1
	self.totalNum=0
	self.unreadNum=0
	self.maxNum=50
end

function peakArenaReportVoApi:getMaxNum()
	return self.maxNum
end

function peakArenaReportVoApi:getFlag()
	return self.flag
end
function peakArenaReportVoApi:setFlag(flag)
	self.flag=flag
end

function peakArenaReportVoApi:getTotalNum()
	return self.totalNum
end
function peakArenaReportVoApi:setTotalNum(totalNum)
	self.totalNum=totalNum
end
function peakArenaReportVoApi:getUnreadNum()
	return self.unreadNum
end
function peakArenaReportVoApi:setUnreadNum(unreadNum)
	self.unreadNum=unreadNum
end

function peakArenaReportVoApi:getReportList()
	if self.reportList==nil then
		self.reportList={}
	end
	return self.reportList
end

function peakArenaReportVoApi:getNum()
	local num=0
	local list=self:getReportList()
	if list then
		num=SizeOfTable(list)
	end
	return num
end

function peakArenaReportVoApi:getReport(rid)
	local list=self:getReportList()
	if list then
		for k,v in pairs(list) do
			if v.rid==rid then
				return v
			end
		end
	end
	return nil
end

function peakArenaReportVoApi:addReport(data,isAddReport)
	if data then
		for k,v in pairs(data) do
			if k=="maxrows" then
				if v and tonumber(v) then
					self:setTotalNum(tonumber(v) or 0)
				end
	        elseif k=="unread" then
	        	if v and tonumber(v) then
	        		self:setUnreadNum(tonumber(v) or 0)
	        	end
	        elseif isAddReport~=false then
				local rid=tonumber(v.rid)
				local uid=v.uid
				local name=peakArenaVoApi:getChallengerName(v.name)
				local enemyId=v.euid
				local enemyName=peakArenaVoApi:getChallengerName(v.ename)
				local time=v.updated_at
				local isVictory=tonumber(v.win) or 0
				local rankChange=0
				local isRead=0
				local grade = v.grade
				local rank = v.rank

	            local lostShip={
					attackerLost={},
					defenderLost={}
				}
				local report={}
				local accessory={}
				local hero={{{},0},{{},0}}
				local superEquip = {0,0}
				local plane = nil
				local aitroops=nil
				local userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon,airShipId

	            if v.content then
	            	if v.content.destroy then
		            	local lostShipTab=v.content.destroy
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
					if v.content.report then
						report=v.content.report
					end
					if v.content.aey then
						accessory=v.content.aey
					end
					if v.content.hh then
						hero=v.content.hh
					end
					if v.content.equip then
						superEquip=v.content.equip
					end
					if v.content.plane then
						plane = v.content.plane
					end
					if v.content.info then
						userinfo=v.content.info
					end
					if v.content.attackerPic then
						attackerPic=v.content.attackerPic
					end
					if v.content.defenserPic then
						defenserPic=v.content.defenserPic
					end

					if v.content.dmginfo then
						dmginfo=v.content.dmginfo
					end
					if v.content.armor then
						armor=v.content.armor
					end
					if v.content.alienWeapon then
						alienWeapon=v.content.alienWeapon
					end
					if v.content.aitroops then
						aitroops=v.content.aitroops
					end
					
					if v.content.airship then
						airShipId=v.content.airship
					end					
				end
                require "luascript/script/game/gamemodel/peakArena/peakArenaReportVo"
				local vo = peakArenaReportVo:new()
		        vo:initWithData(rid,tonumber(v.rtype),uid,name,enemyId,enemyName,time,isRead,isVictory,report,rankChange,lostShip,accessory,false,hero,superEquip,plane,grade,rank,aitroops,airShipId)
		        if base.reportOptimizeSwitch == 1 then
		        	vo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon)
		        end
		        table.insert(self.reportList,vo)
		    end
		end

		if self.reportList and SizeOfTable(self.reportList)>0 then
	        local function sortAsc(a, b)
				if a and b and a.rid and b.rid then
					return a.rid > b.rid
				end
			end
			table.sort(self.reportList,sortAsc)
		end
	
		local maxNum=peakArenaReportVoApi:getMaxNum()
		local totalNum=peakArenaReportVoApi:getTotalNum()
		if totalNum>maxNum then
			peakArenaReportVoApi:setTotalNum(maxNum)
		end
		local unreadNum=peakArenaReportVoApi:getUnreadNum()
		if unreadNum>maxNum then
			peakArenaReportVoApi:setUnreadNum(unreadNum)
		end
		while peakArenaReportVoApi:getNum()>maxNum do
			table.remove(self.reportList,peakArenaReportVoApi:getNum())
		end
	end
	return nil
end

function peakArenaReportVoApi:deleteReport(rid)
	if self.reportList then
		for k,v in pairs(self.reportList) do
			if v.rid==rid then
				table.remove(self.reportList,k)
				local totalNum=self:getTotalNum()
				totalNum=totalNum-1
				if totalNum<0 then
					totalNum=0
				end
				self:setTotalNum(totalNum)
			end
		end
	end
end

function peakArenaReportVoApi:deleteAll()
	if self.reportList~=nil then
		for k,v in pairs(self.reportList) do
			v=nil
		end
		self.reportList=nil
	end
	self.reportList={}
end

function peakArenaReportVoApi:hasMore()
	if self.totalNum>0 then
		if self.totalNum>self:getNum() then
			return true
		end
	end
	return false
end

function peakArenaReportVoApi:setIsRead(rid)
	if self.reportList then
		for k,v in pairs(self.reportList) do
		    if tostring(rid)==tostring(v.rid) then
				if v.isRead==0 then
					v.isRead=1

					local unreadNum=self:getUnreadNum()
					unreadNum=unreadNum-1
					if unreadNum<0 then
						unreadNum=0
					end
					self:setUnreadNum(unreadNum)
				end
			end
		end
	end
end

function peakArenaReportVoApi:isShowAccessory()
	if base.ifAccessoryOpen==1 then
		return true
	end
	return false
end

function peakArenaReportVoApi:isShowHero()
	if base.heroSwitch==1 then
		return true
	end
	return false
end

--是否在邮件面板显示超级装备信息
function peakArenaReportVoApi:isShowSuperEquip(report)
	if base.superEquipSwitch==1 and report.superEquip ~= nil and SizeOfTable(report.superEquip) == 2 and (report.superEquip[1] ~= 0 or report.superEquip[2] ~= 0) then
		return true
	end
	return false
end

function peakArenaReportVoApi:getMinAndMaxRid()
	local minrid,maxrid=0,0
	local num=self:getNum()
	local list=self:getReportList()
	if list and self:getNum()>0 then
		minrid,maxrid=list[num].rid,list[1].rid
	end
	return minrid,maxrid
end

-- 优化过之后，单独请求report
function peakArenaReportVoApi:addReportHeroAccesoryAndLostship(rid,content,isFormat)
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
	-- 给的report等赋值
	local list=self:getReportList()
	local function getReportVo(k)
		local vo
		if k then
			vo = list[k]
		else
			vo = {}
		end
		vo.type=vo.rtype or content.rtype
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

        vo.grade = vo.grade or 0
        vo.rank = vo.rank or 0
        vo.rankChange = vo.rankChange or 0

        local leftUser = {userinfo.attackerVip,userinfo.attackerFc,userinfo.attackerLevel,userinfo.AAName}
        local rightUser = {userinfo.defenserVip,userinfo.defenserFc,userinfo.defenserLevel,userinfo.DAName}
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
	
	if isFormat~=true and list then
		for k,v in pairs(list) do
			if v.rid==rid then
				getReportVo(k)
			end
		end
	else
		return getReportVo()
	end
end

