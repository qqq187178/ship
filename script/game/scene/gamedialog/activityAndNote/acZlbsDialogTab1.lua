acZlbsDialogTab1={}

function acZlbsDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acZlbsDialogTab1:tick()
	
end

function acZlbsDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	local vo = acZlbsVoApi:getAcVo()
    local cfg = acZlbsVoApi:getCfg()
	self.acCfg = cfg

	local timeLabel=GetTTFLabel(getlocal("activity_timeLabel") .. " :"..activityVoApi:getActivityTimeStr(vo.st,vo.et-86400),G_getLS(20,16))
    timeLabel:setColor(ccc3(101,227,254))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_SH - 176))
    self.bgLayer:addChild(timeLabel,5)

    local bg = G_addSp_noPlist(self.bgLayer, "public/acZlbs/acZlbs_banner.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local paramTb = {{},{},{cfg.scoreList[1].scoreGet,cfg.scoreList[2].scoreGet},{cfg.scoreLimit},{}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 4, "acZlbs_tab1_info", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=5})

	self:initContent()

	local bg1 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-395), "acZlbs_cBg1.png", {anchorCcp=ccp(0.5,1), childNum=0, scale=1})  
	local bg2 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-395-250), "acZlbs_cBg2.png", {anchorCcp=ccp(0.5,1), childNum=0, scale=1})  
	local bg3 = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-395-250*2), "acZlbs_cBg3.png", {anchorCcp=ccp(0.5,1), childNum=0, scale=1})  

	G_addLb(bg1, ccp(G_getW(bg1)-20, G_getH(bg1)-33), getlocal("acZlbs_lb3",{}), G_getLS(24,18), {anchorCcp=ccp(1,0.5), childNum=3})
	G_addLb(bg1, ccp(G_getW(bg1)-20, G_getH(bg1)-78), getlocal("acZlbs_lb4",{cfg.resTimes}), G_getLS(38,20), {anchorCcp=ccp(1,0.5), childNum=3, boldFlag=true, fColor=ccc3(255,244,165)})

	G_addLb(bg2, ccp(G_getW(bg2)-20, G_getH(bg2)-33), getlocal("acZlbs_lb5",{}), G_getLS(24,18), {anchorCcp=ccp(1,0.5), childNum=3})
	G_addLb(bg2, ccp(G_getW(bg2)-20, G_getH(bg2)-78), getlocal("acZlbs_lb6",{(cfg.expUP*100)}), G_getLS(38,20), {anchorCcp=ccp(1,0.5), childNum=3, boldFlag=true, fColor=ccc3(255,244,165)})

	G_addWrapLb(bg3, ccp(G_getW(bg3)-20, G_getH(bg3)-56), getlocal("acZlbs_lb7"), G_getLS(30,18), G_getLS(280,G_SW-100), {anchorCcp=ccp(1, 0.5),lbType="right",lbTypeV="center",fColor=ccc3(255,244,165),isBold=true})

	local function btnFunc1()
		G_closeAllCommonDialog()
		strategyCenterVoApi:showMainDialog(self.layerNum)
	end
	G_addBtn(bg1, self.layerNum, ccp(G_getW(bg1)-30, 30), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", btnFunc1, {anchorCcp=ccp(1, 0), childNum=1, touchNum=4})

	local function btnFunc2()
		G_closeAllCommonDialog()
		G_goToDialog("cn",self.layerNum,true,{})
	end
	G_addBtn(bg2, self.layerNum, ccp(G_getW(bg2)-30, 30), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", btnFunc2, {anchorCcp=ccp(1, 0), childNum=1, touchNum=4})

	local function btnFunc3()
		G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("tjlb",self.layerNum + 1)
	end
	G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-75, 40), " ", "acZlbs_zbx.png", "acZlbs_zbx.png", btnFunc3, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=4})
	G_addLb(self.bgLayer, ccp(G_SW-75, 40), getlocal("ac_openBox_btn_cbg",{}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3,fColor=ccc3(255,244,165)})

	return self.bgLayer
end

function acZlbsDialogTab1:refresh()
	self:initContent()
end

function acZlbsDialogTab1:initContent()
	if self.rNode~=nil then
		self.rNode:removeFromParentAndCleanup(true)
		self.rNode=nil
	end
	self.rNode = CCNode:create()
    self.rNode:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.rNode,2)

	local vo = acZlbsVoApi:getAcVo()
    local cfg = acZlbsVoApi:getCfg()

	if base.serverTime > vo.et-86400 then
		local touchBlockTop1=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-200), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 180), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
		G_addWrapLb(touchBlockTop1, getCenterPoint(touchBlockTop1), getlocal("acOver"), 24, G_SW-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
		-- touchBlockTop1:setVisible(false)
	end

	local tBg = G_addSp(self.rNode, ccp(G_SW/2, G_SH-227), "acZlbs_tBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=0, scale=1.3})    
	G_addLb(tBg, ccp(G_getW(tBg)*0.5, G_getH(tBg)*0.5+2), getlocal("acZlbs_lb1",{vo.goldNum}), G_getLS(20,16)/1.3, {anchorCcp=ccp(0.5,0.5), childNum=3})
	G_addWrapLb(self.rNode, ccp(G_SW/2,G_SH-367), getlocal("acZlbs_lb2"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 0.5),lbType="center",fColor=ccc3(227,191,108)})

	-- 宝箱进度条
    local percent = self:getPercentageValue()
        
    local barX,barY = G_SW/2-15, G_SH-345
    local barName1 = "acZlbs_proBg.png"
    local barName2 = "acZlbs_pro.png"
    AddProgramTimer(self.rNode,ccp(barX,barY),11,12,nil,barName1,barName2,13,1.05,1.05)
    local proBar = tolua.cast(self.rNode:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(percent)

    -- 宝箱节点
    self:addScheduleBox(proBar)
end

-- 当前进度百分比
function acZlbsDialogTab1:getPercentageValue()
    local boxList = self.acCfg["topUpList"]
    local len = SizeOfTable(boxList)
    local maxPoint = boxList[len].gemNeed
	local vo = acZlbsVoApi:getAcVo()

	local curPoint= math.min(vo.goldNum, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return boxList[i1].gemNeed
	end

	local function getPer()
		local pW=100/len
		local per=0
		for i=1,len,1 do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if curPoint>=curNum then
				per=per+pW
			else
				per=per+(curPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

-- 进度宝箱
function acZlbsDialogTab1:addScheduleBox(parent)
    local boxList = self.acCfg["topUpList"]
    local len = SizeOfTable(boxList)
    local maxPoint = boxList[len].gemNeed
    local awardTbSize = len

    local perW = G_getW(parent)/awardTbSize
    local function boxTouch(object, name, tag)
        local boxIndex = tag - 1000
        local rFlag = acZlbsVoApi:getBoxRFlag(boxIndex)
        local boxCfg = boxList[boxIndex]

        if rFlag == 0 or rFlag == 2 then
            -- 奖励预览
            local rCfg = boxCfg.r
            local ptb = {}
            ptb.showProNum = true
            ptb.okBtnStr = getlocal("confirm")
            ptb.okFunc = function () end
            G_showReward5(self.layerNum+1, CCSizeMake(540, 300),getlocal("ac_xplr_boxNeedGem", {boxCfg.gemNeed}),rCfg,getlocal("ac_fhjtb_lb_scheduleRewardTitle"), 4, ptb)
            do return end
        end
        
        -- 领奖
		local function realSwitchSubTab(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true and sData.data then
				if sData.data.zlbs then
					acZlbsVoApi:updateData(sData.data.zlbs)
				end
				if sData.data.reward then
					FormatItem2(sData.data.reward, true, true)
				end
				G_dadian2("ac_Zlbs_rechargeR_"..boxIndex, 1)
				self:refresh()
			end
		end
		socketHelper:zlbs_reward(boxIndex,realSwitchSubTab)
    end
    local boxY = G_getH(parent)/2
    for i = 1, awardTbSize, 1 do
        local needSchedule = boxList[i].gemNeed -- 目标进度
        local boxX = i * perW
        local rFlag = acZlbsVoApi:getBoxRFlag(i)


        local boxPic = "acZlbs_box1.png" -- 不能领取的
        local arrowPic = (rFlag == 0) and "acZlbs_arrow2.png" or "acZlbs_arrow1.png"
        if rFlag == 2 then -- 领过的
            boxPic = "acZlbs_box2.png"
        end
        -- 小箭头
        local arrowSp = G_addSp(parent, ccp(boxX, boxY+8), arrowPic, {anchorCcp=ccp(1, 0), childNum=3, noTouch=true})
        -- 宝箱
        local boxSp = G_addSp(parent, ccp(boxX-15, boxY+53), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=4, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        -- boxSp:setScale(70/G_getW(boxSp))
        -- 光效
        local boxEffSp = G_addOneEff(parent, ccp(boxSp:getPositionX()+10, boxSp:getPositionY()), 9, "ac_lzjs_iconEff_v1_",{startIdx=0, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, tag=2000+i, scale=0.9})
        G_setBlendFunc(boxEffSp, GL_SRC_ALPHA, GL_ONE)
        boxEffSp:setVisible(rFlag == 1)

        local numBg = G_addSp(parent, ccp(boxSp:getPositionX()+10, boxY+22), "acZlbs_tBg2.png", {anchorCcp=ccp(0.5, 0), childNum=5})
        local scoreNumLb = G_addWrapLb(numBg, ccp(G_getW(numBg)-5, G_getH(numBg)/2), needSchedule, G_getLS(18, 16), G_SW-10, {anchorCcp=ccp(1, 0.5),lbType="right",childNum=2})
    end
end

function acZlbsDialogTab1:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil
end
