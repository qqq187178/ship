--战损补给面板
fightCompensateSmallDialog=smallDialog:new()

function fightCompensateSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function fightCompensateSmallDialog:init(layerNum,params,closeCallBack)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.rewardInfo then
            fightCompensateVoApi:setData(sData.data.rewardInfo) 
            self:initView(layerNum,fightCompensateVoApi:getData(),closeCallBack)
        end
    end
    socketHelper:fightC_refresh(realSwitchSubTab)
end

function fightCompensateSmallDialog:initView(layerNum,params,closeCallBack)
	self.proLb={}
    self.aTimeLb={}
    self.proSp={}
	base:addNeedRefresh(self)

	self.layerNum = layerNum
	self.params = params

    local dialogWidth,dialogHeight = 500,700
	self.dialogWidth = dialogWidth
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(dialogWidth,dialogHeight))
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(dialogWidth-closeBtnItem:getContentSize().width,dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("fightCompensate_title"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(dialogWidth/2,dialogHeight-23))
    dialogBg:addChild(titleLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(dialogWidth-4,dialogHeight-190))
    blackBg:setPosition(ccp(dialogWidth/2,dialogHeight-65))
    dialogBg:addChild(blackBg)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
      
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    local function getReward()
		if G_checkClickEnable() == false then
			do
				return
			end
		else
			base.setWaitTime = G_getCurDeviceMillTime()
		end

        self.rBtn:setEnabled(false)

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.rewardInfo then
                FormatItem2(G_formatItemS(sData.data.rewardInfo),true,true)
                if #sData.data.cmpsInfo == 0 then
                    fightCompensateVoApi:setRewardState(0)
                end
                self:close()
            end
        end
        socketHelper:fightC_reward(realSwitchSubTab)

	end

	self.rBtn = G_addBtn(self.bgLayer, layerNum, ccp(G_getW(self.bgLayer)/2,40), getlocal("daily_scene_get"), "BtnOkSmall.png", "BtnOkSmall_Down.png", getReward, {anchorCcp=ccp(0.5,0),enabled=false})

    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,15), getlocal("fightCompensate_desc"), G_getLS(20,14), {anchorCcp=ccp(0.5,0),fColor=G_ColorYellowPro})

	self.tvW=dialogWidth
    self.tvH=140
    self.tvLen=#params
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,130), self.layerNum+1, CCSizeMake(self.tvW, dialogHeight-200), callFun, callFun2, self.tvH, self.tvLen)

	return self.dialogLayer
end

function fightCompensateSmallDialog:tvHandler(cell,idx,cellH)
	local pTb = self.params[idx+1]

    local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("fightCompensateBg.png",CCRect(20, 20, 10, 10),function()end)
    bgSprie:setContentSize(CCSizeMake(self.dialogWidth-10, 130))
    bgSprie:setAnchorPoint(ccp(0.5,0))
	bgSprie:setPosition(self.dialogWidth/2,5)
    cell:addChild(bgSprie,1)

	local playerPic = playerVoApi:getPlayerPhotoSpGroup("227",{"b53","111"},"Icon_BG.png",nil,nil)
    playerPic:setAnchorPoint(ccp(0,0.5))
    playerPic:setPosition(ccp(10,G_getH(bgSprie)/2+10))
    bgSprie:addChild(playerPic)

    local cdTime = pTb.et - base.serverTime
	local proStr = G_getCountdownTimeStr(pTb.et - base.serverTime)
    if cdTime < 0 then
        proStr = getlocal("fightCompensate_lb1")
        self.rBtn:setEnabled(true)
    end
	local bkgSp,proSp,proLb = G_addPro(bgSprie, ccp(G_getW(bgSprie)/2-2,48), "common_bar1.png", "common_bar2.png", base.serverTime - pTb.st, pTb.et - pTb.st, {anchorX=0.5,isShowLb=true,scaleX=0.75,proStr=proStr})
    self.proSp[idx+1] = proSp
    proLb:setScaleX(1/0.75)
	self.proLb[idx+1] = proLb
    if cdTime < 0 then
        self.aTimeLb[idx+1] = G_addLb(bgSprie, ccp(95,75), getlocal("fightCompensate_lb2",{G_getDataTimeStr(pTb.st)}), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
    end

	G_addLb(bgSprie, ccp(95,100), getlocal("fightCompensate_aName"), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})

	local function callFun()
        local function nilFun()
            return
        end
        local btnStr,desStr,titleStr
        btnStr = getlocal("confirm")
        desStr = ""
        titleStr = getlocal("fightCompensate_rewardTitle")
        G_showRewardSmallDialog2(self.layerNum+2,FormatItem(G_formatItemS(pTb.r),nil,nil),{},titleStr,nil,nil,700,{armyUniformFlag = 0,showNum=true})
	end
	local rBkg = G_addSp(bgSprie, ccp(G_getW(bgSprie)-10,G_getH(bgSprie)/2+10), "Icon_BG.png", {anchorCcp=ccp(1,0.5),scale=1,callFun=callFun,layerNum=self.layerNum})
	G_addSp(rBkg, ccp(G_getW(rBkg)/2,G_getH(rBkg)/2), "propbox_blue_1.png", {anchorCcp=ccp(0.5,0.5),scale=0.78})
	G_addSp(rBkg, ccp(G_getW(rBkg)-5,5), "datebaseShow2.png", {anchorCcp=ccp(1,0),scale=0.78})

end

function fightCompensateSmallDialog:tick()

    for k, v in pairs(self.proLb) do
		local pTb = self.params[k]
        local cdTime = pTb.et - base.serverTime
		local proStr = G_getCountdownTimeStr(pTb.et - base.serverTime)
        if cdTime < 0 then
            proStr = getlocal("fightCompensate_lb1")
            if self.aTimeLb[k] == nil then
                if self ~= nil and self.tv ~= nil then
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
        else
            if self.proSp and self.proSp[k] then
                local scaleX = (base.serverTime - pTb.st)/(pTb.et - pTb.st)
                if scaleX < 0 then
                    scaleX = 0
                end
                self.proSp[k]:setScaleX(scaleX)
            end
        end
		v:setString(proStr)
	end

end

function fightCompensateSmallDialog:dispose()
	base:removeFromNeedRefresh(self)

    if self.dialogLayer then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end

	self.proLb = nil
    self.aTimeLb = nil
    self.proSp=nil

    self = nil
end