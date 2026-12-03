expeditionVoApi={
	userInfo={},

	reportList={},
	flag=-1,
	maxNum=10,
	shopInfo={},
}



function expeditionVoApi:clear()
	self:clearUserInfo()
	self:clearReport()
	self:clearShop()
end

function expeditionVoApi:clearUserInfo()
	self.userInfo={}
end

function expeditionVoApi:clearShop()
	self.shopInfo={}
end

function expeditionVoApi:initShop(tb,rt)
	self:clearShop()
	if tb~=nil then
		self.shopInfo=tb
		if rt then
			self.userInfo.rt=rt
		end
	end
end

function expeditionVoApi:getShop()
	return self.shopInfo
end

function expeditionVoApi:initVo(tb)
	self:clearUserInfo()
	if tb~=nil then
	   self.userInfo.atkName=tb.info.user[1]
	   self.userInfo.atkPhoto=tb.info.user[2]
	   self.userInfo.atkLv=tb.info.user[3]
	   self.userInfo.atkPower=tb.info.user[4]
	   self.userInfo.uid=tb.info.user[5]
	   self.userInfo.troopsNum=tb.info.user[6]
	   self.userInfo.aName=tb.info.user[7]
	   if tb.info.user[8] or tb.info.user[9] then
		   self.userInfo.atkPhoto2={tb.info.user[8],tb.info.user[9]}
	   end
	   self.userInfo.atkTroops=tb.info.at
	   self.userInfo.atkHero=tb.info.ah
	   self.userInfo.deadTank=tb.info.dt
	   self.userInfo.deadHero=tb.info.dh
	   self.userInfo.atkAI=tb.info.ai
	   self.userInfo.deadAITroops=tb.info.dai
	   self.userInfo.killTank=tb.info.kt
	   self.userInfo.eid=tb.eid
	   self.userInfo.reward=tb.info.r
	   self.userInfo.reset=tb.reset
	   self.userInfo.grade=tb.info.grade
	   self.userInfo.point=tb.point
	   self.userInfo.buy=tb.info.buy
	   self.userInfo.win=tb.info.win
	   self.userInfo.airship=tb.info.airship
	   self.userInfo.deadairship=tb.info.dairship

	   --self.userInfo.rt=tb.info.rt
	   --新版扫荡可以扫到第几关
	   self.userInfo.raidgrade=0
	   if tb.info.raidgrade then
		   self.userInfo.raidgrade=tb.info.raidgrade
	   end
	   -- 累计次数，用于判断扫荡  新加
	   self.userInfo.acount=tb.acount or 0

	   -- 远征宝箱奖励相关数据
	   if tb.stage then
			-- 远征宝箱进度（已击败部队数量）
			self.userInfo.defeatNum = tb.stage[1] or 0

			-- 远征宝箱领取状态 {10, 15, 20}
		    self.userInfo.boxStatusTb = tb.stage[2] or {}

			-- 上次宝箱进度重置的时间戳
			self.userInfo.lastBoxRefreshTime = tb.stage[3] or 0
	   end

	   -- 连续通关失败次数
	   self.userInfo.failnum = tb.failnum

	    -- 初始化远征军已经死亡的超级装备
        superEquipVoApi:clearEquipCanNotUse(11)
	    if tb.info.dse and type(tb.info.dse)=="table" then
	    	for k,v in pairs(tb.info.dse) do
	    		superEquipVoApi:setEquipCanNotUse(11,k,v)
	    	end
	    end

	    -- 先清空阵亡的飞机
		planeVoApi:clearEquipCanNotUse(11)
	    -- 初始化远征军已经死亡的飞机
	    if tb.info.dpe and type(tb.info.dpe)=="table" then
	    	planeVoApi:setEquipCanNotUse(11,tb.info.dpe)
	    end

	   if self.userInfo.reward==nil then
	   	  self.userInfo.reward={}
	   end
	   if self.userInfo.deadHero==nil then
		  self.userInfo.deadHero={}
	   end
	   if self.userInfo.deadTank==nil then
		  self.userInfo.deadTank={}
	   end
	   if self.userInfo.atkHero==nil then
	   	  self.userInfo.atkHero={}
	   end
	   if self.userInfo.buy==nil then
	   	  self.userInfo.buy={}
	   end

	   if self.userInfo.win==nil then
	   	  self.userInfo.win=false
	   end

	end

end


function expeditionVoApi:getRewardPoint(eid)
	  require "luascript/script/config/gameconfig/expeditionCfg"
      local cfg = expeditionCfg.reward
	  local point = 0
	  local ee = eid
	  local addreward =cfg['s'..ee]
	  if addreward.point~=nil then 

	      if addreward.rate.p~=nil and addreward.rate.p>0 then
	          point=addreward.point+math.floor((math.pow(self:getGrade(),0.8)*addreward.rate.p))
	      else
	          point=addreward.point
	      end
	      
	  end
	  return point
end

function expeditionVoApi:getRefreshTime()
	return self.userInfo.rt
end

function expeditionVoApi:getTroopsNum()
	return self.userInfo.troopsNum
end

function expeditionVoApi:getAname()
	return self.userInfo.aName
end

function expeditionVoApi:getWin()
	return self.userInfo.win
end

function expeditionVoApi:setPoint(point)
	self.userInfo.point=point
end

function expeditionVoApi:addBuy(id)
	table.insert(self.userInfo.buy,id)
end

function expeditionVoApi:isSoldOut(id)
	local isSoldOut = false
	for k,v in pairs(self.userInfo.buy) do
		if v==id then
			isSoldOut = true
			break
		end
	end
	return isSoldOut
end

-- 远征积分
function expeditionVoApi:getPoint()
	if self.userInfo and self.userInfo.point then
		return self.userInfo.point
	end
	return 0
end

-- 活动等给远征积分（相当于道具）
function expeditionVoApi:addPoint(addPoint)
	local point = self.userInfo.point or 0
	self.userInfo.point = point+addPoint
end

-- 远征宝箱已击败部队数量
function expeditionVoApi:getDefeatNum()
	return self.userInfo.defeatNum
end

-- 远征宝箱上次重置时间
function expeditionVoApi:getLastRefreshTs()
	return self.userInfo.lastBoxRefreshTime
end

function expeditionVoApi:setLastRefreshTs(time)
	self.userInfo.lastBoxRefreshTime = time
end

-- 根据宝箱的索引找到对应宝箱配置的key
function expeditionVoApi:getBoxKey(index)
	return self:getBoxStageCfg()[index]
end

-- 降级标志位（用于提示玩家是否降低难度）
function expeditionVoApi:getReduceFlag()
	local failnum = self.userInfo.failnum
	local cfgNum = expeditionVoApi:getFailTimeCfg() -- 失败到这次的时候会触发降阶提示
	local flag = 0
	if failnum >= cfgNum - 1 then
		flag = 1
	end
	return flag
end

-- 远征宝箱领取状态
function expeditionVoApi:getDailyBoxStatus()
	return self.userInfo.boxStatusTb
end

-- 远征宝箱的阶段性奖励通关数配置
function expeditionVoApi:getBoxStageCfg()
	return expeditionCfg.stage
end

-- 奖励配置
function expeditionVoApi:getBoxRewardCfg()
	return expeditionCfg.stageReward
end

-- 远征宝箱进度
function expeditionVoApi:getBoxPer()
	local stageCfg = expeditionVoApi:getBoxStageCfg()
    local boxNum = #stageCfg -- 箱子个数

    local defeatNum = expeditionVoApi:getDefeatNum() -- 当前击败部队数量
    local maxNum = stageCfg[boxNum] -- 领到最后一个宝箱需要击败额部队数量
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return stageCfg[i]
    end

    local function getPer()
        local pW=100/boxNum
        local per=0
        for i=1,boxNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if defeatNum>=curNum then
                per=per+pW
            else
                per=per+(defeatNum-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end

	local percentage = getPer()
	return percentage
end

-- 远征宝箱奖励配置
function expeditionVoApi:getDailyBoxCfg(index)
	local key = self:getBoxKey(index)
	local boxRewardCfg = self:getBoxRewardCfg()
	local cfg
	if key and boxRewardCfg[key] then
		cfg = boxRewardCfg[key]
	end
	return cfg
end

-- 获取某个箱子的状态 -1 不满足条件 -2 已领取 0 可领取
function expeditionVoApi:getBoxFlag(index)
	local flag = -1
    local statusTb = self:getDailyBoxStatus() -- 每个箱子是否领取过的状态
    local defeatNum = self:getDefeatNum() -- 当前击败部队数量
	local stageCfg = self:getBoxStageCfg() -- 每个箱子的领取奖励条件

	if defeatNum < stageCfg[index] then -- 条件不足
		flag = -1
	else
		local hasGot = false
		for i = 1, #statusTb do
			if statusTb[i] == stageCfg[index] then
				hasGot = true
				break
			end
		end
		if hasGot == true then -- 已领取
			flag = -2
		else
			flag = 0
		end
	end
	return flag
end

-- 远征宝箱开关是否开启
function expeditionVoApi:checkBoxOpenFlag()
	local flag = false
	if base.expeditionBoxSwitch == 1 then
		flag = true
	end
	return flag
end

function expeditionVoApi:getFailTimeCfg()
    local failTime = expeditionCfg.failTime
    return failTime
end

function expeditionVoApi:getGradeDown()
    local gradeDown = expeditionCfg.gradeDown
    return gradeDown
end

function expeditionVoApi:getGrade()
	return self.userInfo.grade
end
function expeditionVoApi:getDeadHero()
	return self.userInfo.deadHero
end

function expeditionVoApi:getDeadAITroops()
    return self.userInfo.deadAITroops
end

function expeditionVoApi:getDeadTank()
	local tb1={}
	for k,v in pairs(tankVoApi:getAllTanks()) do
		local tb2 = {}
		tb2.id="a"..k
		
		local leftNum =0
		local tnum=v[1]
		local deadNum = 0
		if self.userInfo.deadTank[tb2.id]~=nil then
			deadNum = self.userInfo.deadTank[tb2.id]
		end
		tb2.num=deadNum

		if tnum~=nil then
			leftNum = tnum-deadNum
			if leftNum<=0 then
			   leftNum=0
			end
		end
		tb2.leftNum=leftNum
		tb2.power=tonumber(tankCfg[k].fighting)
		table.insert( tb1, tb2 )

	end

	table.sort(tb1,function(a,b) return tonumber(a.power)>tonumber(b.power) end)

	-- for k,v in pairs(self.userInfo.deadTank) do
	-- 	local tb2 = {}
	-- 	tb2.id=k
	-- 	tb2.num=v
	-- 	local leftNum =0
	-- 	local tnum=tankVoApi:getAllTanks()[tonumber(RemoveFirstChar(k))]
	-- 	if tnum~=nil then
	-- 		leftNum = tnum[1]-v
	-- 		if leftNum<=0 then
	-- 		   leftNum=0
	-- 		end
	-- 	end
	-- 	tb2.leftNum=leftNum
	-- 	table.insert( tb1, tb2 )
	-- end

	return tb1,self.userInfo.deadTank
end

function expeditionVoApi:getExpeditionVo()
	return self.userInfo
end

function expeditionVoApi:getEid()
	return self.userInfo.eid

end

function expeditionVoApi:getUid()
	return self.userInfo.uid
end

function expeditionVoApi:getName()
	return self.userInfo.atkName
end

function expeditionVoApi:getLevel()
	return self.userInfo.atkLv
end

--得到远征军的头像信息
function expeditionVoApi:getPhoto()
	return self.userInfo.atkPhoto
end

--得到远征军的头像框和挂饰信息
function expeditionVoApi:getPhoto2()
	return self.userInfo.atkPhoto2
end

function expeditionVoApi:getPower()
	return FormatNumber(self.userInfo.atkPower)
end

function expeditionVoApi:getTroops()
	local ktb=self.userInfo.killTank
	local atb = G_clone(self.userInfo.atkTroops)
	if ktb~=nil then
		for k,v in pairs(atb) do
			if v[2]~=nil and ktb[k]~=nil then
				v[2]=v[2]-ktb[k]
			end
		end
	end
	return atb
end

function expeditionVoApi:getAtkHeroTb()
	return self.userInfo.atkHero
end

function expeditionVoApi:getAtkAITb()
	return self.userInfo.atkAI
end


function expeditionVoApi:getAirShipId()
	return self.userInfo.airship
end

function expeditionVoApi:getShowTank()
	local aid = nil
	for k,v in pairs(self.userInfo.atkTroops) do
		if v[2]~=nil then
			aid=v[1]
			break
		end
	end
	local sp=G_getTankPic(tonumber(RemoveFirstChar(aid)))
	return sp
end

function expeditionVoApi:reward(id)
	table.insert(self.userInfo.reward,id)
end

function expeditionVoApi:isHaveLeftTanks()
	local isHave = false
	for k,v in pairs(self:getDeadTank()) do
		if v.leftNum>0 then
			isHave=true
			break
		end
	end
	return isHave
end


function expeditionVoApi:isAllReward()
	local isAll=true
	if expeditionVoApi:getEid()>1 then
        for i=1,expeditionVoApi:getEid()-1 do
        	if self:isReward(i)==false then
        		isAll=false
        	end
        end
    end
	return isAll
end

function expeditionVoApi:isReward(id)
	local isReward = false
	for k,v in pairs(self.userInfo.reward) do
		if v==id then
			isReward = true
			break
		end
	end
	return isReward
end

function expeditionVoApi:getHeroTb()
	local heroTb=G_clone(heroVoApi:getHeroList())

	if SizeOfTable(self.userInfo.deadHero)==0 then
		for k,v in pairs(heroTb) do
			if heroVoApi:isInQueueByHid(v.hid) then
				v.isDead=2
			else
				v.isDead=3
			end
		end
	end
	

	for k,v in pairs(self.userInfo.deadHero) do
		for i,j in pairs(heroTb) do
			if j.hid==v then
				j.isDead=1
							
			end
		end
	end
	for k,v in pairs(heroTb) do
		if v.isDead~=1 then
			if heroVoApi:isInQueueByHid(v.hid) then
				v.isDead=2
				
			else
				v.isDead=3
				
			end
		end
	end
	-- for k,v in pairs(heroTb) do
	-- 	print("heroTb=",k,v,v.isDead)
	-- end
	table.sort(heroTb,function(a,b) return tonumber(a.isDead)>tonumber(b.isDead) end)


	return heroTb
end

function expeditionVoApi:getLeftNum()
	require "luascript/script/config/gameconfig/expeditionCfg"
    local tNum=expeditionCfg.resetNum[playerVoApi:getVipLevel()+1]
	local num=self.userInfo.reset
	local rNum=tNum-num
	return rNum
end

-------------------以下远征战报-----------------------
function expeditionVoApi:clearReport()
	self:deleteAll()
	self.flag=-1
end
function expeditionVoApi:deleteAll()
	if self.reportList~=nil then
		for k,v in pairs(self.reportList) do
			v=nil
		end
		self.reportList=nil
	end
	self.reportList={}
end

function expeditionVoApi:getMaxNum()
	return self.maxNum
end

function expeditionVoApi:getFlag()
	return self.flag
end
function expeditionVoApi:setFlag(flag)
	self.flag=flag
end

function expeditionVoApi:getReportList()
	if self.reportList==nil then
		self.reportList={}
	end
	return self.reportList
end

function expeditionVoApi:getNum()
	local num=0
	local list=self:getReportList()
	if list then
		num=SizeOfTable(list)
	end
	return num
end

function expeditionVoApi:getReport(rid)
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

function expeditionVoApi:addReport(data)
	if data then
		for k,v in pairs(data) do
			local rid=tonumber(v.id)
			local uid=playerVoApi:getUid()
			local name=playerVoApi:getPlayerName()
			local enemyId=tonumber(v.receiver) or 0
			local enemyName=v.dfname or ""
			local enemyLevel=v.dlvl or 1
			local time=tonumber(v.update_at) or 0
			local isVictory=tonumber(v.isvictory) or 0
			local place=tonumber(v.eid)

            
			require "luascript/script/game/gamemodel/expedition/expeditionReportVo"
            local vo = expeditionReportVo:new()
	        vo:initWithData(rid,tonumber(v.type),uid,name,enemyId,enemyName,enemyLevel,time,isVictory,place)
	        table.insert(self.reportList,vo)
		end

		if self.reportList and SizeOfTable(self.reportList)>0 then
	        local function sortAsc(a, b)
				if a and b and a.time and b.time then
					return a.time > b.time
				end
			end
			table.sort(self.reportList,sortAsc)
		end
	
		local maxNum=expeditionVoApi:getMaxNum()
		while expeditionVoApi:getNum()>maxNum do
			print("self.reportList[expeditionVoApi:getNum()].rid",self.reportList[expeditionVoApi:getNum()].rid)
			table.remove(self.reportList,expeditionVoApi:getNum())
		end
		return vo
	end
	return nil
end

function expeditionVoApi:getReportContent(reportId,callback)
	local function expeditionGetlogContentHandler(fn,data)
		base:cancleWait()
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if sData.data and sData.data.expeditionlog then
	    		local contentData = sData.data.expeditionlog
	    		if contentData then
					local reportVo = self:getReport(reportId)
					if reportVo then
						local lostShip={
							attackerLost={},
							defenderLost={}
						}
						local report={}
						local accessory={}
						local hero={{{},0},{{},0}}
						local superEquip = {0,0}
						local plane
						local userinfo,attackerPic,defenserPic,dmginfo
					    if contentData.content then
					    	if contentData.content.lostShip then
					        	local lostShipTab=contentData.content.lostShip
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
							if contentData.content.report and type(contentData.content.report)=="table" then
								report=contentData.content.report
							end
							if contentData.content.aey and type(contentData.content.aey)=="table" then
								accessory=contentData.content.aey
							end
							if contentData.content.hh and type(contentData.content.hh)=="table" then
								hero=contentData.content.hh
							end
							if contentData.content.se and type(contentData.content.se)=="table" then
								superEquip=contentData.content.se
							end
							if contentData.content.plane and type(contentData.content.plane)=="table" then
								plane=contentData.content.plane
							end
							if contentData.content.userinfo then
								userinfo=contentData.content.userinfo
							end
							if contentData.content.attackerPic then
								attackerPic=contentData.content.attackerPic
							end
							if contentData.content.defenserPic then
								defenserPic=contentData.content.defenserPic
							end

							if contentData.content.dmginfo then
								dmginfo=contentData.content.dmginfo
							end
						end
						reportVo:initContentWithData(report,lostShip,accessory,hero,superEquip,plane)
						if base.reportOptimizeSwitch == 1 then
				        	reportVo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo)
				        end
				        if callback then
				        	callback(reportVo)
				        end
					end
				end
			end
	    end
	end
	base:setWait()
	socketHelper:expeditionGetlogContent(reportId,expeditionGetlogContentHandler)
end

function expeditionVoApi:deleteReport(rid)
	if self.reportList then
		for k,v in pairs(self.reportList) do
			if v.rid==rid then
				table.remove(self.reportList,k)
			end
		end
	end
end

function expeditionVoApi:setIsRead(rid)
	if self.reportList then
		for k,v in pairs(self.reportList) do
		    if tostring(rid)==tostring(v.rid) then
				if v.isRead==0 then
					v.isRead=1
				end
			end
		end
	end
end

function expeditionVoApi:isShowAccessory()
	if base.ifAccessoryOpen==1 then
		return true
	end
	return false
end

function expeditionVoApi:isShowHero()
	if base.heroSwitch==1 then
		return true
	end
	return false
end

--是否在邮件面板显示超级装备信息
function expeditionVoApi:isShowSuperEquip(report)
	if base.superEquipSwitch==1 and report.superEquip ~= nil and SizeOfTable(report.superEquip) == 2 and (report.superEquip[1] ~= 0 or report.superEquip[2] ~= 0) then
		return true
	end
	return false
end
-------------------以上远征战报-----------------------
-- 新加 (远征新加 扫荡 商店手动刷新)
function expeditionVoApi:getAcount()
	return self.userInfo.acount
end

function expeditionVoApi:setAcount(acount)
	self.userInfo.acount = acount
end

function expeditionVoApi:setBuy(buy)
	self.userInfo.buy = buy or {}
end

function expeditionVoApi:initRfcAdnRft(rfc,rft)
	self.userInfo.rfc=rfc
	self.userInfo.rft=rft
end

function expeditionVoApi:getRft()
	return self.userInfo.rft
end

function expeditionVoApi:getRfc()
	return self.userInfo.rfc
end

function expeditionVoApi:getRefreshCost()
	local count = self:getRfc() or 0
	local num = count+1
	local cost = 0
    require "luascript/script/config/gameconfig/expeditionCfg"
	local refreshCost = expeditionCfg.refreshCost or {}
	if num>=#refreshCost then
		cost=refreshCost[#refreshCost]
	else
		cost=refreshCost[num]
	end
	return cost
end

-- 自动刷新
function expeditionVoApi:isToday()
	local isToday=true
	if self.userInfo and self.userInfo.rt and base.serverTime>self.userInfo.rt then
		isToday=false
	end
	return isToday
end

function expeditionVoApi:getChallengeNum()
	return SizeOfTable(expeditionCfg.challenge)
end

function expeditionVoApi:getRaidgrade()
	return self.userInfo.raidgrade
end

function expeditionVoApi:isShowNewRaidBtn()
	if base.ea==1 then
		local acount = self:getAcount() or 0
		if self:getWin() or acount<expeditionCfg.acount  then
			local eid=self:getEid()
			local raidIndex=self:getRaidgrade()
			if eid and raidIndex and eid<raidIndex then
				return true,raidIndex
			end
		else
			return false
		end
	end
	return false
end

-- 远征商店主界面
function expeditionVoApi:showExpeditionDialog(layerNum)
    local function callback(fn,data)
         local ret,sData=base:checkServerData(data)
         if ret==true then
            require "luascript/script/game/scene/gamedialog/expedition/expeditionDialog"
            local vrd=expeditionDialog:new()
            local vd = vrd:init(layerNum)
        end
    end
    socketHelper:expeditionGet(callback)
end

-- 战报列表界面
function expeditionVoApi:showReportListDialog(layerNum)
	local dialog
	if expeditionVoApi:checkBoxOpenFlag() == true then
		require "luascript/script/game/scene/gamedialog/expedition/expeditionReportDialogNew"
		dialog=expeditionReportDialogNew:new()
	else
		require "luascript/script/game/scene/gamedialog/expedition/expeditionReportDialog"
		dialog=expeditionReportDialog:new()
	end
	local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_fightRecord"),true,layerNum)
	sceneGame:addChild(layer,layerNum)
end

-- 远征商店界面
function expeditionVoApi:showShopDialog(layerNum)
	if base.mergedShopSwitch == 1 then
		local function refreshPointLb()
		  if self and self.pointLb and tolua.cast(self.pointLb,"CCLabelTTF") then
			  self.pointLb:setString(tostring(expeditionVoApi:getPoint()))
		  end
		end
		local td = allShopVoApi:showAllPropDialog(layerNum,"expe",nil,refreshPointLb)
  	else
		local function reCallback(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true then
				require "luascript/script/game/scene/gamedialog/expedition/expeditionShopDialog"
				local dialog=expeditionShopDialog:new()
				local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("expeditionShop"),true,layerNum)
				sceneGame:addChild(layer,layerNum)
				
			end
		end

		socketHelper:expeditionGetshop(reCallback)
  	end
end

-- 领取远征宝箱奖励
function expeditionVoApi:getExpeditionBoxReward(index, callBack)
	local key = self:getBoxKey(index)
	local rewardCfg = self:getDailyBoxCfg(index)
	local grade = self:getGrade()
	local function reCallback(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			-- 奖励提示
			local reward=FormatItem(rewardCfg)

			for m,n in pairs(reward) do
				if n.type == "n" then
					n.num = math.floor(n.num * grade ^ 0.4)
				else
					G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
				end
			end
			G_showRewardTip(reward,true)

			G_dadian2("expedition_boxReward_"..index, 1) -- 打点

			if callBack then
				callBack()
			end
		end
	end
	socketHelper:expeditionGetBoxReward(key, reCallback)
end