-- 神秘档案 进度界面
acSmdaScheduleSD=newSmallDialog:new()

function acSmdaScheduleSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	G_ap("public/acSmda/acSmdaImage")
	return nc
end

function acSmdaScheduleSD:initOtherParams(params)
	if params and params.smdaType then
		self.smdaType = params.smdaType
	end
end

function acSmdaScheduleSD:dispose()
	G_rp("public/acSmda/acSmdaImage")
end

function acSmdaScheduleSD:initContent()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
	end

	self.bgLayer = LuaCCSprite:createWithSpriteFrameName("acSmda_mainBg.png",function()end)
	self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 2)
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer, 2)

	self.dialogWidth = self.bgLayer:getContentSize().width
	self.dialogHeight = self.bgLayer:getContentSize().height

	self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(525,500))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 100))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    local titleLb = G_addWrapLb(self.bgLayer, ccp(126, self.dialogHeight-69), getlocal("activity_smda_title_v5"), G_getLS(24,20), 160, {fColor=G_ColorBlack,anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local vo = acSmdaVoApi:getAcVo(self.smdaType)
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.contentBg,ccp(self.conW*0.5,self.conH-20),getlocal("activity_timeLabel").."\n"..timeStr,G_getLS(20, 16),{fColor=ccc3(95,57,19),anchorCcp=ccp(0.5,0.5),childNum=2})

    local paramTb = {}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(self.conW-50, self.conH-20), 2, "ac_smda_info_",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=2})

    local bg = G_addSp(self.contentBg, ccp(self.conW/2,self.conH-43), "acSmda_heroBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=3})
    G_addSp(bg, getCenterPoint(bg), "acSmda_partBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

    local heroKey = acSmdaVoApi:getMrthlbSelectHeroStr()
    if heroKey then
        local cIdx = string.find(heroKey,"_") + 1
        local spAdd=heroVoApi:getHeroIcon(string.sub(heroKey,cIdx),nil,nil,nil,nil,nil,nil,nil,{showBg=false})
        spAdd:setAnchorPoint(ccp(1,0))
        spAdd:setPosition(G_getW(bg)-29.5,2)
        bg:addChild(spAdd, 1)
    end

    local partTb = {}
    local rewardCfg = acSmdaVoApi:getCfg(self.smdaType,"rewardList")
    local partNum = #rewardCfg
    local posTb = {ccp(55,77.5),ccp(176.5,117),ccp(125,51.5),ccp(210,77.5),ccp(302,87),ccp(317,34.5),ccp(407.5,77.5)}
    local posTb2 = {ccp(18,137),ccp(116,137),ccp(91,68),ccp(212,91),ccp(297,137),ccp(251,16),ccp(384,137)}
    for k,v in pairs(rewardCfg) do
    	local partSp = G_addSp(bg, posTb[k], "acSmda_part"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
    	if acSmdaVoApi:getScore(self.smdaType) >= v.pointNeed then
    		partSp:setVisible(false)
    	else
    		partSp:setVisible(true)
    	end
    	local numBgSp = G_addSp(bg, posTb2[k], "acSmda_numBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=4})
    	G_addLb(numBgSp,getCenterPoint(numBgSp),k,16,{anchorCcp=ccp(0.5,0.5),childNum=1})
    end

    local progress,barSp = AddProgramTimer(self.contentBg,ccp(self.conW/2-15,self.conH-345),11,22,nil,"acSmda_bar1.png","acSmda_bar2.png",33)
    local barPercent = acSmdaVoApi:getSchedule(self.smdaType)
    progress:setPercentage(barPercent*100)

	local rwdIconTb = {}

    local function rewardCallBackRefresh(index)
    	if self:checkLayerValid() == true then
    		if rwdIconTb[index] then
    			local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acSmda_box"..acSmdaVoApi:getRewardStatus(self.smdaType,index)..".png")
			    rwdIconTb[index]:setDisplayFrame(frame)
    		end
    	end
    end
    local iconHeight = 50
    local oneDis = G_getW(barSp)/partNum
    local posXTb = G_getIconSequencePosx(1,oneDis,G_getPx(progress)-G_getW(barSp)/2,partNum)
    for k,v in pairs(rewardCfg) do
    	local posX = oneDis+posXTb[k]
	    local posY = G_getPy(progress)-G_getH(barSp)/2
	    G_addSp(self.contentBg, ccp(posX, posY), "acSmda_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=5})
	    G_addLb(self.contentBg,ccp(posX, posY+30),v.pointNeed,G_t5,{anchorCcp=ccp(0.5,0.5),childNum=5})
	    local function clickItemIcon()
    		if acSmdaVoApi:getRewardStatus(self.smdaType,v.index) == 1 then
				local function rewardCallBack()
					rewardCallBackRefresh(v.index)
				end
				acSmdaVoApi:requestReward(rewardCallBack,self.smdaType,v.index)
			else
				local tmp
				if v.showType == 1 then -- 将领魂魄
					tmp = {}
					local rwdItem = acSmdaVoApi:getRewardItem(v)
					if rwdItem then
						table.insert(tmp,rwdItem)
					end
				elseif v.showType == 2 then -- 宝箱
					tmp = FormatItem(v.r,nil,true)
				end
				G_showRewardSmallDialog2(self.layerNum+1, tmp, nil, getlocal("ac_ryml_tab1"), nil, nil, 400, {showNum=true,showName=true,cellHeight = 160})
	    	end
	    end
    	local sp = G_addSp(self.contentBg, ccp(posX,posY-45), "acSmda_box"..acSmdaVoApi:getRewardStatus(self.smdaType,v.index)..".png", {layerNum=self.layerNum, isNoBg=true, touchNum=6, callFun=clickItemIcon, anchorCcp=ccp(0.5,0.5), childNum=5})
    	sp:setScale(iconHeight/G_getH(sp))
    	rwdIconTb[v.index] = sp
    end
    local scoreLb = G_addLb(self.contentBg,ccp(self.conW/2, 40), getlocal("ac_smda_score_"..acSmdaVoApi:getCfg(self.smdaType,"pointType"),{acSmdaVoApi:getScore(self.smdaType)}),G_getLS(20,18),{anchorCcp=ccp(0.5,0.5),childNum=5})
    local propCfg = acSmdaVoApi:getCfg(self.smdaType,"scoreProp")
    if propCfg then
	    local propItem = FormatItem(propCfg)[1]
	    local propItemSp = G_addItem(self.contentBg, self.layerNum, ccp(G_getPx(scoreLb)-G_getW(scoreLb)/2, G_getPy(scoreLb)), 45, propItem, {isNoBg=true,touchNum=6,isShowNum=false,anchorCcp=ccp(1,0.5),childNum=5})
	end
end


