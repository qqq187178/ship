alienWeaponTradeReportVoApi={ -- 异星武器 护航战报接口
	reportList={},
	flag=-1,
	totalNum=0,
	unreadNum=0,
	maxNum=20,
}

function alienWeaponTradeReportVoApi:clear()
	self:deleteAll()
	self.flag=-1
	self.totalNum=0
	self.unreadNum=0
	self.maxNum=20
end

-- 请求战报列表（不包含content）
function alienWeaponTradeReportVoApi:requestReportList(callback,isPage,minrid,maxrid)
	local flag=self:getFlag()
	if flag==-1 then
		-- 如果不是翻页，需要重置reporteList
		if isPage~=true then
			self:deleteAll()
		end
		local function getlogCallback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	if sData.data and sData.data.log then
	        		self:addReport(sData.data.log)
					self:setFlag(1)
				end
	        end
	        if callback then
				callback()
			end
	    end
	    socketHelper:alienWeaponReportList(getlogCallback,2,minrid,maxrid,isPage,1)
	else
		if callback then
			callback()
		end
	end
end

-- 请求战报content
function alienWeaponTradeReportVoApi:requestReportContent(callback,reportId)
    local function getContentCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.content then
				alienWeaponTradeReportVoApi:addReportHeroAccesoryAndLostship(reportId,sData.data.content)
			end
		end
		if callback then
			callback()
		end
	end
	socketHelper:alienWeaponReportContent(getContentCallBack,2,reportId)
end

-- 全部已读
function alienWeaponTradeReportVoApi:readAllReport(callback)
	local function readAllCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			self:setUnreadNum(0)
		end
		if callback then
			callback()
		end
	end
	socketHelper:alienWeaponReportReadAll(readAllCallBack,2)
end

-- 优化过之后，单独请求report
function alienWeaponTradeReportVoApi:addReportHeroAccesoryAndLostship(rid,content)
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
	local plane = {{0,0},{0,0}}
	local badge = {{0,0,0,0,0,0},{0,0,0,0,0,0}}
	local userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon
    if content then
    	if content.lostShip then
        	local lostShipTab=content.lostShip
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
			        	local tmpTb = {}
			        	for k,v in pairs(attackerTotal) do
			        		if v[1] and v[2] then
			        			if tmpTb[v[1]]==nil then
			        				tmpTb[v[1]]=v[2]
			        			else
			        				tmpTb[v[1]]=tmpTb[v[1]]+v[2]
			        			end
				        	end
			        	end
			        	lostShip.attackerTotal =FormatItem({o=tmpTb},false)
			        end
			        if defenderTotal then
			        	local tmpTb = {}
			        	for k,v in pairs(defenderTotal) do
			        		if v[1] and v[2] then
				        		if tmpTb[v[1]]==nil then
			        				tmpTb[v[1]]=v[2]
			        			else
			        				tmpTb[v[1]]=tmpTb[v[1]]+v[2]
			        			end
				        	end
			        	end
			        	lostShip.defenderTotal =FormatItem({o=tmpTb},false)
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
		if content.se then
			superEquip=content.se
		end
		if content.userinfo then
			userinfo=content.userinfo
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
			plane = content.plane
		end
		if content.badge then
			badge = content.badge
		end
	end

	-- 给的report等赋值
	local list=self:getReportList()
	if list then
		for k,v in pairs(list) do
			if v.rid==rid then
				v.report=report or {}
				v.accessory=accessory or {}
				v.hero=hero or {{{},0},{{},0}}
				v.lostShip=lostShip or {}
				v.initReport=true
				v.superEquip=superEquip
				v.userinfo = userinfo
				v.attackerPic = attackerPic
				v.defenserPic = defenserPic
				v.dmginfo=dmginfo or {}
				v.armor=armor or {{0,{}},{0,{}}}
                v.alienWeapon=alienWeapon or {{0,{}},{0,{}}}
                v.plane = plane or {{0,0},{0,0}}
                v.badge = badge or {{0,0,0,0,0,0},{0,0,0,0,0,0}}
			end
		end
	end
end

function alienWeaponTradeReportVoApi:getMaxNum()
	return self.maxNum
end

function alienWeaponTradeReportVoApi:getFlag()
	return self.flag
end
function alienWeaponTradeReportVoApi:setFlag(flag)
	self.flag=flag
end

function alienWeaponTradeReportVoApi:getTotalNum()
	return self.totalNum
end
function alienWeaponTradeReportVoApi:setTotalNum(totalNum)
	self.totalNum=totalNum
end
function alienWeaponTradeReportVoApi:getUnreadNum()
	return self.unreadNum
end
function alienWeaponTradeReportVoApi:setUnreadNum(unreadNum)
	self.unreadNum=unreadNum or 0
end

function alienWeaponTradeReportVoApi:getReportList()
	if self.reportList==nil then
		self.reportList={}
	end
	return self.reportList
end

function alienWeaponTradeReportVoApi:getNum()
	local num=0
	local list=self:getReportList()
	if list then
		num=SizeOfTable(list)
	end
	return num
end

function alienWeaponTradeReportVoApi:getReport(rid)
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

function alienWeaponTradeReportVoApi:addReport(data,isAddReport)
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
				local rid=tonumber(v.id)
				local uid=playerVoApi:getUid()
				local name=playerVoApi:getPlayerName()
				local enemyId=tonumber(v.receiver) or 0
				local enemyName=alienWeaponTradeVoApi:getRobotNameStr(v.dfname or "")
				local time=tonumber(v.ts) or 0
				local isVictory=tonumber(v.isvictory) or 0
				local rankChange=tonumber(v.rank) or 0
				local isRead=tonumber(v.isRead) or 0

	            local lostShip={
					attackerLost={},
					defenderLost={}
				}
				local report={}
				local accessory={}
				local hero={{{},0},{{},0}}
				local superEquip = {0,0}
				local plane = {{0,0},{0,0}}
				local userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon
	            if v.content then
	            	if v.content.lostShip then
		            	local lostShipTab=v.content.lostShip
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
					if v.content.se then
						superEquip=v.content.se
					end
					if v.content.userinfo then
						userinfo=v.content.userinfo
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
					if v.content.plane then
						plane = v.content.plane
					end
				end
                require "luascript/script/game/gamemodel/alienWeapon/alienWeaponTradeReportVo"
				local vo = alienWeaponTradeReportVo:new()
				-- 此处第二位type写死2，代表防守方，护航战报列表都是被其他玩家攻击的战报
		        vo:initWithData(rid,2,uid,name,enemyId,enemyName,time,isRead,isVictory,report,rankChange,lostShip,accessory,false,hero,superEquip,plane)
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
	
		local maxNum=alienWeaponTradeReportVoApi:getMaxNum()
		local totalNum=alienWeaponTradeReportVoApi:getTotalNum()
		if totalNum>maxNum then
			alienWeaponTradeReportVoApi:setTotalNum(maxNum)
		end
		local unreadNum=alienWeaponTradeReportVoApi:getUnreadNum()
		if unreadNum>maxNum then
			alienWeaponTradeReportVoApi:setUnreadNum(unreadNum)
		end
		while alienWeaponTradeReportVoApi:getNum()>maxNum do
			table.remove(self.reportList,alienWeaponTradeReportVoApi:getNum())
		end
		return vo
	end
	return nil
end

function alienWeaponTradeReportVoApi:deleteReport(rid)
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

function alienWeaponTradeReportVoApi:deleteAll()
	if self.reportList~=nil then
		for k,v in pairs(self.reportList) do
			v=nil
		end
		self.reportList=nil
	end
	self.reportList={}
end

function alienWeaponTradeReportVoApi:hasMore()
	if self.totalNum>0 then
		if self.totalNum>self:getNum() then
			return true
		end
	end
	return false
end

function alienWeaponTradeReportVoApi:setIsRead(rid)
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

function alienWeaponTradeReportVoApi:isShowAccessory()
	if base.ifAccessoryOpen==1 then
		return true
	end
	return false
end

function alienWeaponTradeReportVoApi:isShowHero()
	if base.heroSwitch==1 then
		return true
	end
	return false
end

--是否在邮件面板显示超级装备信息
function alienWeaponTradeReportVoApi:isShowSuperEquip(report)
	-- print("report.superEquip: ",report.superEquip[1],report.superEquip[2])
	if base.superEquipSwitch==1 and report.superEquip ~= nil and SizeOfTable(report.superEquip) == 2 and (report.superEquip[1] ~= 0 or report.superEquip[2] ~= 0) then
		return true
	end
	return false
end

function alienWeaponTradeReportVoApi:getMinAndMaxRid()
	local minrid,maxrid=0,0
	local num=self:getNum()
	local list=self:getReportList()
	if list and self:getNum()>0 then
		minrid,maxrid=list[num].rid,list[1].rid
	end
	return minrid,maxrid
end
