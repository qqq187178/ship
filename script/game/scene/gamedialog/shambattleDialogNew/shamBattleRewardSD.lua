-- 新版军演个人积分奖励小面板 
shamBattleRewardSD=smallDialog:new()

function shamBattleRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function shamBattleRewardSD:init(layerNum,dialogSize,closeCallback)
    self.layerNum = layerNum
    self.closeCallback = closeCallback
    -- 积分奖励数据
    self.MyScore = arenaVoApi:getArenaVo().score or 0
    self.pointReward = arenaVoApi:getPointRewardCfg() or {}
    self.numCell = SizeOfTable(self.pointReward)
    self.bgSize = dialogSize

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-closeBtnItem:getContentSize().height-8))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("shanBattleReward_title")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)

    -- 底下的黑背景
    local blackBgPosY = 10
    local blackHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 10 - blackBgPosY
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, blackBgPosY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgSize.width - 10, blackHeight), {anchorCcp=ccp(0.5, 0), childNum=1, opacity=120})


    self:initContent() -- 主体内容

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	topBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height - 50))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(640,320)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-200))
	dialogBg:addChild(bottomBg)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
    
end

function shamBattleRewardSD:initContent()
    local fontSize = G_getLS(20,18)
    self.noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height/2), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.noDataLb:setVisible(self.numCell <= 0)

    local layerW = self.bgSize.width
    local layerH = self.bgSize.height - 50

    -- 顶上的描述信息
    local backSprie=G_addScale9Sp(self.bgLayer, ccp(layerW/2, layerH), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(layerW-10, 155), {anchorCcp=ccp(0.5, 1), childNum=1} )
    local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    -- 当前积分
    local myStr = getlocal("serverwar_my_point")..self.MyScore
    local scoreLb=G_addLb(mBkg2, getCenterPoint(mBkg2), myStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    self.myScoreLb=myScoreLb
    -- 描述
    local lbBeginX = 30
    local successStr = getlocal("shanBattle_successScore",{getlocal("serverwar_point").."+"..arenaCfg.winPoint})
    local successLb = G_addWrapLb(backSprie, ccp(lbBeginX, G_getH(backSprie) - 40), successStr, G_getLS(20,16), 160, {anchorCcp=ccp(0, 1), lbType="left"})

    local failureStr = getlocal("shanBattle_failureScore",{getlocal("serverwar_point") .. "+" .. arenaCfg.losePoint})
    local failureLb = G_addWrapLb(backSprie, ccp(lbBeginX + G_getW(successLb) + 5, G_getH(backSprie) - 40), failureStr, G_getLS(20,16), 320, {anchorCcp=ccp(0, 1), lbType="left"})

    local desStr = getlocal("shanBattle_scoreDes") .. "\n" .. getlocal("shanBattle_refreshScore")
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_getW(backSprie) - 10, 70),desStr,G_getLS(20,18),kCCTextAlignmentLeft)
    desTv:setPosition(ccp(lbBeginX, 10))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(80)
    backSprie:addChild(desTv)
                

    -- 一键领取按钮
    local function batchGetReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)

        local hasReward = false
        local drTb =  arenaVoApi:getDr()
        for i=1, self.numCell do
            local data = self.pointReward[i]
            if self.MyScore>=data.point and self:isLingqujiangli(i)==false then
                hasReward = true
                table.insert(drTb,i)
            end
        end

        if hasReward == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb21"), 28)
            do return end
        end

        local function callFunc(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                arenaVoApi:setDr(drTb)
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end

                if self.closeCallback then
                    self.closeCallback()
                end
                self:updateUI()
                -- self:close()
            end

        end

        socketHelper:shamBattleBatchGetScoreReward(callFunc)
    end

    local getItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",batchGetReward,1000,getlocal("activity_fqdzz_one_key_reward"),G_getLS(20, 16))
    getItem:setAnchorPoint(ccp(0.5, 0.5))
    local menu=CCMenu:createWithItem(getItem);
    menu:setPosition(ccp(layerW/2, 35))
    menu:setTouchPriority(-(self.layerNum-1)*20-7);
    self.bgLayer:addChild(menu, 3)

    local tvY = 70
    local tvHeight = backSprie:getPositionY() - G_getH(backSprie) - 80
    local cellHeight = 100
    if self.numCell > 0 then
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(layerW, tvHeight), callFun, callFun2, cellHeight, self.numCell)
    end

end

function shamBattleRewardSD:tvHandler(cell,idx,cellH)

    local cellIndex = idx + 1
    local cellData = self.pointReward[cellIndex]
    local cellBkgStr = "acDE_cellBkg.png"

    -- 背景
    local backsprite = G_addScale9Sp(cell, ccp(self.bgSize.width/2, cellH), cellBkgStr, CCRect(15, 15, 1, 1), CCSizeMake(self.bgSize.width - 10, cellH - 5), {anchorCcp=ccp(0.5, 1), touchNum=2, layerNum=self.layerNum})
                    
    -- 奖励展示
    local tb = cellData.reward
    local item = FormatItem(tb)
    for k,v in pairs(item) do
        local iconSp = G_getItemIcon(v,70,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(10+(k-1)*80, backsprite:getContentSize().height/2)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        backsprite:addChild(iconSp)
        
        local numLb = GetTTFLabel(v.num,G_t11)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(ccp(iconSp:getContentSize().width-5,5))
        iconSp:addChild(numLb)
    end

    -- 积分值
    local numPoint = cellData.point
    local numStr = getlocal("serverwar_reward_desc2", {numPoint})
    local numLb = G_addLb(backsprite, ccp(265, G_getH(backsprite)/2), numStr, G_getLS(20,16), {anchorCcp=ccp(0, 0.5), fColor=ccc3(232, 199, 140)})

    local fontSize = G_getLS(20, 16)
    local btnPos = ccp(G_getW(backsprite) - 80, G_getH(backsprite)/2)
    if self.MyScore>=cellData.point and self:isLingqujiangli(cellIndex)==false then
        local function touchReward()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
        
                local function getScoreReward(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        local drTb =  arenaVoApi:getDr()
                        table.insert(drTb,cellIndex)
                        arenaVoApi:setDr(drTb)
        
                        local nameStr=getlocal("you_get_title")
                        for k,v in pairs(item) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                            if k==SizeOfTable(item) then
                                nameStr=nameStr .. v.name .. "*" .. v.num
                            else
                                nameStr=nameStr .. v.name .. "*" .. v.num .. ","
                            end
                        end
        
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nameStr,30)
                                        
                        -- self:recorderToReward()
                        self:updateUI()
                    end
                end
        
                socketHelper:shamBattleGetScoreReward(cellIndex,getScoreReward)
            end
        end
        local rewardItem,rewardMenu = G_addBtn(backsprite, self.layerNum, btnPos, "", "newUI_btn1.png", "newUI_btn1.png", touchReward,{anchorCcp=ccp(0.5, 0.5), touchNum=3, childNum=1})
        rewardItem:setScale(115/G_getW(rewardItem))
                        
        G_addWrapLb(backsprite, btnPos, getlocal("ac_anniversary2_btn_get"), fontSize, 100, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    elseif self.MyScore>=cellData.point and self:isLingqujiangli(cellIndex)==true then                        
        local alreadyLb = G_addWrapLb(backsprite, btnPos, getlocal("activity_hadReward"), fontSize, 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    else
        local noZigeLb = G_addWrapLb(backsprite, btnPos, getlocal("noReached"), fontSize, 105, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorRed})
    end
end

function shamBattleRewardSD:updateUI()
    if self.noDataLb then
        self.noDataLb:setVisible(self.numCell <= 0)
    end

    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function shamBattleRewardSD:isLingqujiangli(idx)
    local drTb = arenaVoApi:getDr()
    local flag=false
    for k,v in pairs(drTb) do
        if v==idx then
            flag=true
            break
        end
    end
    return flag
end

function shamBattleRewardSD:dispose()

    self.myScoreLb = nil
    self.MyScore = nil
    self.pointReward = nil
    self.numCell = nil

	self.layerNum = nil
	self.bgSize = nil
    self.noDataLb = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end