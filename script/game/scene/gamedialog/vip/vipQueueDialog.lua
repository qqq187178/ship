--等待队列已满, 加速或者去升级vip的提示面板
vipQueueDialog=smallDialog:new()

--param type: 1为建筑 2为生产坦克 3为改装坦克 4为科技研究 5为道具生产 6为出战部队
function vipQueueDialog:new(type)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.type=type

	G_ap("boatImage/newUI2/newUI_build_troops")
	return nc
end

--param speedCallback: 加速完成之后的回调
--param data: 一些队列需要传参数进来
function vipQueueDialog:init(layerNum,speedCallback,data)
	self.isTouch=nil
	self.layerNum=layerNum
	self.speedCallback=speedCallback
	self.data=data
	
	local function closeFun()
		print("jdslfjdslfjds")
		return self:close()
	end
	
	self.bgLayer=G_addScale9Sp(sceneGame, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {layerNum=self.layerNum, anchorCcp=ccp(0,0), touchNum=1, childNum=self.layerNum, opacity=180, callFun=closeFun})
	self.dialogLayer=self.bgLayer
	self:show()

	self:initUpContent()
	if self:checkShowRecharge() then
		self:initDownContent()
	end
	return self.bgLayer
end

function vipQueueDialog:initUpContent()
	local bkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5+5), "newUI_build_troops_bkg2.png", {anchorCcp=ccp(0.5,0), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=function()end})
	local bw,bh=G_getW(bkg),G_getH(bkg)

	local descStr=""
	if(self.type==6)then
		descStr=getlocal("vipQueue_desc12")
	else
		if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
            descStr = getlocal("vipQueue_desc11")..getlocal("building_auto_upgrade_quick")
        else
            descStr = getlocal("vipQueue_desc11")
        end
	end
	G_addLabelView(bkg, self.layerNum, ccp(180, bh-100),CCSizeMake(360, 80), descStr, {})

	local function onSpeedUp()
		PlayEffect(audioCfg.mouseClick)
		self:speedUp()
	end
	local btnX=460
	local btnStr= self.type==6 and "activity_heartOfIron_goto" or "accelerateBuild"
	G_addBtn(bkg, self.layerNum, ccp(btnX,10), getlocal(btnStr), "BtnCancleSmall.png", "BtnCancleSmall_Down.png", onSpeedUp, {anchorCcp=ccp(0.5,0)})

	if(self.type~=6)then
		G_addSp(bkg, ccp(btnX-15, 92), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
	    G_addLb(bkg, ccp(btnX-10, 92), "x"..self:getSpeedUpCost(), 20, {anchorCcp=ccp(0,0.5), childNum=2})
	end
end

function vipQueueDialog:initDownContent()
	local bkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5-5), "newUI_build_troops_bkg1.png", {anchorCcp=ccp(0.5,1), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=function()end})
	local bw,bh=G_getW(bkg),G_getH(bkg)

	local downType=self:getDownType()
	local descStr
	local needVip,needGems
	if(downType==2)then
		descStr=getlocal("vipQueue_desc22",{playerVoApi:getVipLevel()})
	else
		needVip,needGems=self:getNextQueueVipAndGem()
		descStr=getlocal("vipQueue_desc21",{playerVoApi:getVipLevel(),needGems,needVip})
	end
	G_addLabelView(bkg, self.layerNum, ccp(180, bh-100),CCSizeMake(360, 80), descStr, {})

	local function onClickDownBtn()
		PlayEffect(audioCfg.mouseClick)
		self:dealWithVip()
	end
	local btnStr= downType==2 and "buy" or "recharge"
	local btnX=460
	G_addBtn(bkg, self.layerNum, ccp(btnX,10), getlocal(btnStr), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", onClickDownBtn, {anchorCcp=ccp(0.5,0)})

	if(downType==2)then
		local costGems=playerCfg.buildQueuePrice[playerVoApi:getBuildingSlotNum() + 1]
		
		local pid=tonumber(RemoveFirstChar(playerCfg.buildTroopsItemId))
		local hasNum=bagVoApi:getItemNumId(pid)
		local costNum=0
		local addStr=""
		if hasNum>0 then
			local propCfg=propCfg["p"..pid]
			costNum=math.min(math.floor(costGems/propCfg.gemCost), hasNum)
			local cgems=costNum*propCfg.gemCost
			costGems=costGems-cgems
			addStr=getlocal("newUI_speed_lb38", {costNum, getlocal(propCfg.name), cgems})
		end
		G_addSp(bkg, ccp(btnX-15, 92), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
	    G_addLb(bkg, ccp(btnX-10, 92), "x"..costGems, 20, {anchorCcp=ccp(0,0.5), childNum=2})
	end
end

function vipQueueDialog:checkShowRecharge()
	if(self.type==1 and buildingSlotVoApi:getCanHaveSlotsMaxNum()>playerVoApi:getBuildingSlotNum())then
		return true
	end
	local queueCfg
	if(self.type==1)then
		queueCfg=playerCfg.vip4BuildQueue
	elseif(self.type==6)then
		queueCfg=playerCfg.actionFleets
	else
		queueCfg=playerCfg.vipProuceQueue
	end
	queueCfg=Split(queueCfg,",")
	local vipLv=playerVoApi:getVipLevel()
	local curNum=tonumber(queueCfg[vipLv + 1])
	local maxVip=#queueCfg
	local nextVip
	for i=vipLv + 2,maxVip do
		local nextNum=tonumber(queueCfg[i])
		if(nextNum>curNum)then
			nextVip=i - 1
			break
		end
	end
	if(nextVip and nextVip<playerVoApi:getMaxLvByKey("maxVip"))then
		return true
	else
		return false
	end
end

function vipQueueDialog:getSpeedUpCost()
	local costTime
	if(self.type==1)then
		local recentSlot=buildingSlotVoApi:getShortestSlot()
		if(recentSlot)then
			costTime=recentSlot.et - base.serverTime
		end
		costTime=math.max(0, costTime-playerVoApi:getFreeTime())
	elseif(self.type==2)then
		local recentSlot=tankSlotVoApi:getCurProduceSlot(self.data)
		if(recentSlot)then
			costTime=recentSlot.et - base.serverTime
		end
	elseif(self.type==3)then
		local recentSlot=tankUpgradeSlotVoApi:getCurProduceSlot(self.data)
		if(recentSlot)then
			costTime=recentSlot.et - base.serverTime
		end
	elseif(self.type==4)then
		local allSlot = technologySlotVoApi:getAllSlotSortBySt()
		local recentSlot=allSlot[1]
		if recentSlot and recentSlot.et~=nil then
			costTime=recentSlot.et - base.serverTime
			costTime=math.max(0, costTime-playerVoApi:getFreeTime())
		else
			costTime=0
		end
	elseif(self.type==5)then
		local recentSlot=workShopSlotVoApi:getProductSolt()
		if(recentSlot)then
			costTime=recentSlot.et - base.serverTime
		end
	end
	if(costTime==nil or costTime<0)then
		costTime=0
	end
	local costGems=TimeToGems(costTime)
	return costGems
end

--点击加速按钮
function vipQueueDialog:speedUp()
	--如果是出战部队的话, 按钮是跳转, 否则才是加速
	if(self.type==6)then
        require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
		local td=tankDefenseDialog:new(self.layerNum)
		local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,self.layerNum)
		td:tabClick(1)
		sceneGame:addChild(dialog,self.layerNum)
		self:close()
	else
		self.cost=self:getSpeedUpCost()
		if self.cost>0 then
			local needGems=getlocal("speedUp",{self.cost})
			if self.cost>playerVoApi:getGems() then --金币不足
				GemsNotEnoughDialog(nil,nil,self.cost - playerVoApi:getGems(),self.layerNum + 1,self.cost)
			else
				local function onConfirm()
					self:doSpeedUp()
				end
				local addContent
                local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                	local speedupType
                	if(self.type==1)then
						speedupType="building"
					elseif(self.type==2)then
						speedupType="tankadd"
					elseif(self.type==3)then
						speedupType="tankdiy"
					elseif(self.type==4)then
						speedupType="tech"
					elseif(self.type==5)then
						speedupType="prop"
					end
					local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
                    if open and vo.speedup and vo.speedup[speedupType] then
                      local speedCfg = vo.speedup[speedupType]
                      addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*self.cost),math.ceil(speedCfg[2]*self.cost)})
                    end
                end
                if addContent then
                	smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),needGems,addContent,nil,self.layerNum + 1)
                else
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),needGems,nil,self.layerNum + 1)
			    end
			end
		else
			self:doSpeedUp()
		end
	end
end

--确认加速, 与后台通信
function vipQueueDialog:doSpeedUp()
	local cost=self:getSpeedUpCost()
	if(cost~=self.cost)then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
		self:close()
		do return end
	end
	if(self.type==1)then
		local recentSlot=buildingSlotVoApi:getShortestSlot()
		if(recentSlot==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
			self:close()
			do return end
		end
		local function serverSuperUpgrade(fn,data)
			if base:checkServerData(data)==true then  
				local cost,discount
                local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                    local speedupType
                	if(self.type==1)then
						speedupType="building"
					elseif(self.type==2)then
						speedupType="tankadd"
					elseif(self.type==3)then
						speedupType="tankdiy"
					elseif(self.type==4)then
						speedupType="tech"
					elseif(self.type==5)then
						speedupType="prop"
					end
					local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
                    if open and vo.currentCost>0 and vo.rand>0 then
                       cost = vo.currentCost
                       discount = vo.rand
                       vo:resetDiscountAndCost()
                    end
                end
				if buildingVoApi:superUpgradeBuild(recentSlot.bid,cost,discount) then --加速成功
					base:tick()
				end
				if(self.speedCallback)then
					self:speedCallback()
				end
				self:close()
			end
		end
		if buildingVoApi:checkSuperUpgradeBuildBeforeServer(recentSlot.bid)==true then
			socketHelper:superUpgradeBuild(recentSlot.bid,buildingVoApi:getBuildiingVoByBId(recentSlot.bid).type,serverSuperUpgrade)
		end
	elseif(self.type==2)then
		local recentSlot=tankSlotVoApi:getCurProduceSlot(self.data)
		if(recentSlot==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
			self:close()
			do return end
		end
		local tid=tonumber(recentSlot.itemId)
		local nums=tonumber(recentSlot.itemNum)
		local slotid=tonumber(recentSlot.slotId)
		local tankname=getlocal(tankCfg[tankSlotVoApi:getSlotBySlotid(self.data,slotid).itemId].name)
		local function serverSuperUpgrade(fn,data)
			if base:checkServerData(data)==true then
				local slot = tankSlotVoApi:getSlotBySlotid(self.data,slotid)
				if slot and chapterTaskVoApi then
					chapterTaskVoApi:addTaskProgressByType("jq6",tonumber(slot.itemNum),slot.itemId)
				end
				local finishedTip = getlocal("promptProduceFinish",{tankname})
				local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                    local speedupType
                	if(self.type==1)then
						speedupType="building"
					elseif(self.type==2)then
						speedupType="tankadd"
					elseif(self.type==3)then
						speedupType="tankdiy"
					elseif(self.type==4)then
						speedupType="tech"
					elseif(self.type==5)then
						speedupType="prop"
					end
					local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
                    if open and vo.currentCost>0 and vo.rand>0 then
                       finishedTip=finishedTip..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                       vo:resetDiscountAndCost()
                    end
                end
				smallDialog:showTipsDialog("SuccessPanelSmall.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishedTip,28)
				G_cancelPush("t"..self.data.."_"..recentSlot.slotId,G_TankProduceTag)
				eventDispatcher:dispatchEvent("tankslot.speedup")
				if(self.speedCallback)then
					self:speedCallback()
				end
				self:close()
			end
		end
		socketHelper:speedupTanks(self.data,slotid,tid,nums,serverSuperUpgrade)
	elseif(self.type==3)then
		local recentSlot=tankUpgradeSlotVoApi:getCurProduceSlot(self.data)
		if(recentSlot==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
			self:close()
			do return end
		end
		local tid=tonumber(recentSlot.itemId)
		local nums=tonumber(recentSlot.itemNum)
		local slotid=tonumber(recentSlot.slotId)
		local tankname=getlocal(tankCfg[tankUpgradeSlotVoApi:getSlotBySlotid(self.data,slotid).itemId].name)
		local function serverSuperUpgrade(fn,data)
			if base:checkServerData(data)==true then
				if base:checkServerData(data)==true then
					local finishedTip = getlocal("promptProduceFinish",{tankname})
					local vo =activityVoApi:getActivityVo("speedupdisc")
	                if vo and activityVoApi:isStart(vo) then
	                    local speedupType
	                	if(self.type==1)then
							speedupType="building"
						elseif(self.type==2)then
							speedupType="tankadd"
						elseif(self.type==3)then
							speedupType="tankdiy"
						elseif(self.type==4)then
							speedupType="tech"
						elseif(self.type==5)then
							speedupType="prop"
						end
						local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
	                    if open and vo.currentCost>0 and vo.rand>0 then
	                       finishedTip=finishedTip..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
	                       vo:resetDiscountAndCost()
	                    end
	                end
					smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishedTip,28)
					G_cancelPush("t"..self.data.."_"..recentSlot.slotId,G_TankProduceTag)
					tankVoApi:cancleUpgrade(self.data,recentSlot.slotId)
				end
				eventDispatcher:dispatchEvent("tankslot.speedup")
				if(self.speedCallback)then
					self:speedCallback()
				end
				self:close()
			end
		end
		socketHelper:speedupUpgradeTanks(self.data,slotid,tid,nums,serverSuperUpgrade)
	elseif(self.type==4)then
		local allSlot = technologySlotVoApi:getAllSlotSortBySt()
		local recentSlot=allSlot[1]
		if(recentSlot==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
			self:close()
			do return end
		end
		local function superServerHandler(fn,data)
			if base:checkServerData(data)==true then
				local cost,discount
                local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                    local speedupType
                	if(self.type==1)then
						speedupType="building"
					elseif(self.type==2)then
						speedupType="tankadd"
					elseif(self.type==3)then
						speedupType="tankdiy"
					elseif(self.type==4)then
						speedupType="tech"
					elseif(self.type==5)then
						speedupType="prop"
					end
					local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
                    if open and vo.currentCost>0 and vo.rand>0 then
                       cost = vo.currentCost
                       discount = vo.rand
                       vo:resetDiscountAndCost()
                    end
                end
				technologyVoApi:superUpgrade(recentSlot.tid,cost,discount)
				eventDispatcher:dispatchEvent("techslot.speedup")
				if(self.speedCallback)then
					self:speedCallback()
				end
				self:close()
			end
		end
		local result,reason=technologyVoApi:checkSuperUpgradeBeforeSendServer(recentSlot.tid)
		if result==false then
			if reason==1 then --升级已完成
				smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,self.layerNum+1)
				if(self.speedCallback)then
					self:speedCallback()
				end
			end
			self:close()
		else
			socketHelper:superUpgradeTech(recentSlot.tid,superServerHandler) --通知服务器
		end
	elseif(self.type==5)then
		local recentSlot=workShopSlotVoApi:getProductSolt()
		if(recentSlot==nil)then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4001"),30)
			self:close()
			do return end
		end
		local pid=tonumber(recentSlot.itemId)
		local propName=propCfg["p"..pid].name
		local nums=tonumber(recentSlot.itemNum)
		local slotId=recentSlot.slotId
		local function serverSuperUpgrade(fn,data)
			if base:checkServerData(data)==true then 
			    local finishedTip = getlocal("promptProduceFinish",{getlocal(propName)})
				local vo =activityVoApi:getActivityVo("speedupdisc")
                if vo and activityVoApi:isStart(vo) then
                    local speedupType
                	if(self.type==1)then
						speedupType="building"
					elseif(self.type==2)then
						speedupType="tankadd"
					elseif(self.type==3)then
						speedupType="tankdiy"
					elseif(self.type==4)then
						speedupType="tech"
					elseif(self.type==5)then
						speedupType="prop"
					end
					local open = acSpeedUpDiscVoApi:checkIfOpen(speedupType)
                    if open and vo.currentCost>0 and vo.rand>0 then
                       finishedTip=finishedTip..getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                       vo:resetDiscountAndCost()
                    end
                end 
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),finishedTip,28)
				G_cancelPush("p".."_"..slotId,G_ItemProduceTag)
				eventDispatcher:dispatchEvent("workshopslot.speedup")
				if(self.speedCallback)then
					self:speedCallback()
				end
				self:close()
			end
		end
		socketHelper:speedUpProps(slotId,pid,nums,serverSuperUpgrade)
	else
	end
end

--return 1: VIP等级不足，队列达到上限
--return 2: 当前VIP等级的新队列未购买（建筑队列提示）
function vipQueueDialog:getDownType()
	if(self.type==1 and buildingSlotVoApi:getCanHaveSlotsMaxNum()>playerVoApi:getBuildingSlotNum())then
		return 2
	else
		return 1
	end
end

--获取出现下一个队列所需要的vip等级和金币
--return vip等级和还需要的金币
function vipQueueDialog:getNextQueueVipAndGem()
	local queueCfg
	if(self.type==1)then
		queueCfg=playerCfg.vip4BuildQueue
	elseif(self.type==6)then
		queueCfg=playerCfg.actionFleets
	else
		queueCfg=playerCfg.vipProuceQueue
	end
	queueCfg=Split(queueCfg,",")
	local vipLv=playerVoApi:getVipLevel()
	local curNum=tonumber(queueCfg[vipLv + 1])
	local maxVip=#queueCfg
	local nextVip
	for i=vipLv + 2,maxVip do
		local nextNum=tonumber(queueCfg[i])
		if(nextNum>curNum)then
			nextVip=i - 1
			break
		end
	end
	if(nextVip)then
		local gemCfg
		if(platCfg.platCfgPlayerVipCfg[G_curPlatName()]~=nil)then
			gemCfg=Split(platCfg.platCfgPlayerVipCfg[G_curPlatName()],",")
		else
			gemCfg=Split(playerCfg.gem4vip,",")
		end
		local needGems=tonumber(gemCfg[nextVip])
		local rechargedGems=playerVoApi:getVipExp()
		return nextVip,needGems - rechargedGems
	else
		return 0,0
	end
end

function vipQueueDialog:dealWithVip()
	if(self:getDownType()==2)then
		local costGems=tonumber(playerCfg.buildQueuePrice[playerVoApi:getBuildingSlotNum() + 1])
		if playerVoApi:getGems()<costGems then
			GemsNotEnoughDialog(nil,nil,costGems - playerVoApi:getGems(),self.layerNum + 1,costGems)
			do return end
		end
		local function callback()
			local function serverBuyBuildingSolt(fn,data)
				if base:checkServerData(data)==true then
					smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("promptBuyBuildingQueue",{playerVoApi:getBuildingSlotNum()}),nil,self.layerNum + 1)
					self:close()
				end
			end
			socketHelper:buyBuildingSlot(serverBuyBuildingSolt)
		end
		local pid=tonumber(RemoveFirstChar(playerCfg.buildTroopsItemId))
		local hasNum=bagVoApi:getItemNumId(pid)
		local costNum=0
		local addStr=""
		if hasNum>0 then
			local propCfg=propCfg["p"..pid]
			costNum=math.min(math.floor(costGems/propCfg.gemCost), hasNum)
			local cgems=costNum*propCfg.gemCost
			costGems=costGems-cgems
			addStr=getlocal("newUI_speed_lb38", {costNum, getlocal(propCfg.name), cgems})
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callback,getlocal("dialog_title_prompt"),getlocal("buyQueueContent",{costGems})..addStr,nil,self.layerNum + 1)
 	else
		vipVoApi:showRechargeDialog(self.layerNum)
		self:close()
	end
end

function vipQueueDialog:dispose()
	G_rp("boatImage/newUI2/newUI_build_troops")
end
