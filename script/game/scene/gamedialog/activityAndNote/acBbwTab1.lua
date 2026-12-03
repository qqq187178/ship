-- 表白屋第一个页签
acBbwTab1=commonDialog:new()

function acBbwTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.dmSpTb = nil--弹幕集合
    nc.dmAddTs = nil--弹幕新建时间
    nc.dmIntervals = nil--弹幕间隔时间
    nc.dmBgSize = nil--弹幕移动区间
    nc.dmIndex = nil--下一个弹幕的索引
    nc.dmIndexReset = 0--是否重置弹幕索引
    nc.dmDirect=0--弹幕所在位置 0 左边 1右边

    nc.selectedTaskIndex = 0--当前点击送礼的任务索引

    return nc
end 

function acBbwTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBbwTab1:initTableView()
    self:initBanner()
    self:initTabLayer1()
end

function acBbwTab1:initBanner()
    local sy=G_SH-150
    local bkgStr = "public/acBbw/acBbw_banner.jpg"
	local bannerBkg = G_addSp_noPlist(self.bgLayer, bkgStr, ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=4, childNum=2})
    local bannerW = G_getW(bannerBkg)
    local bannerH = G_getH(bannerBkg)
    local fontSize = G_getLS(20, 18)
    -- 活动时间
    local timeStr1 = acBbwVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(bannerBkg, ccp(bannerW/2, bannerH - 15), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, bannerW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
    -- i
    local vo = acBbwVoApi:getAcVo()
    local keyI = "ac_bbw_info"
    if vo.version == 4 then
        keyI = "ac_bbw4_info"
    end
    G_addInfoBtn(bannerBkg, self.layerNum, ccp(bannerW - 25, bannerH - 25),  4, keyI, {touchNum=8, anchorCcp=ccp(1, 0.5), paramTb={{},{},{},acBbwVoApi:getSectionNumCfg()}})

    -- 活动描述
    G_addWrapLb(bannerBkg, ccp(bannerW/2, bannerH - 55), getlocal("ac_bbw_rewardTip"), fontSize, bannerW - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
end

function acBbwTab1:initTabLayer1()
    -- 背景图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acBbw/acBbw_bkg.jpg", ccp(G_SW*0.5, G_SH - 150), {anchorCcp=ccp(0.5, 1), childNum=1})

    --下部分
    local bottomBg = G_addSp(self.bgLayer, ccp(G_SW*0.5,10), "ac_bbw_taskBox_Bg.png", {anchorCcp=ccp(0.5,0), childNum=2})
    
    local rightW = 120
    local leftW = 582 - rightW
    local fontSize = G_getLS(20,18)
    local taskTip = GetTTFLabelWrap(getlocal("ac_bbw_tip",{acBbwVoApi:getTaskNum(),acBbwVoApi:taskGetLimit()}),fontSize,CCSizeMake(leftW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    
    bottomBg:setContentSize(CCSizeMake(G_SW,math.max(142 + taskTip:getContentSize().height + 20,174)))
    
    taskTip:setAnchorPoint(ccp(0.5,0.5))
    taskTip:setPosition(ccp(bottomBg:getPositionX() - bottomBg:getContentSize().width*0.5 + leftW*0.5,bottomBg:getPositionY() + 142 + (bottomBg:getContentSize().height - 142)*0.5))
    self.bgLayer:addChild(taskTip, 2)
    taskTip:setTag(12)
    
    local posX,posY = bottomBg:getContentSize().width - rightW*0.5,10
    local viewLb = GetTTFLabelWrap(getlocal("ac_bbw_rewardView"),fontSize,CCSizeMake(rightW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    viewLb:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(viewLb)
    viewLb:setColor(ccc3(250,240,175))
    viewLb:setPosition(posX,posY)

    posY = posY + viewLb:getContentSize().height

    local function viewReward( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwRewardSDialog"
        local td = acBbwRewardSDialog:new()
        td:init(self.layerNum+1)
    end
    local viewIcon = LuaCCSprite:createWithSpriteFrameName("ac_bbw_icon2.png",viewReward)
    viewIcon:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(viewIcon)
    viewIcon:setPosition(ccp(posX, posY))
    viewIcon:setTouchPriority(-(self.layerNum-1)*20-5)

    posY = posY + viewIcon:getContentSize().height + 10

    local myLb = GetTTFLabelWrap(getlocal("ac_bbw_myLottery"),fontSize,CCSizeMake(rightW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    myLb:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(myLb)
    myLb:setColor(ccc3(250,240,175))
    myLb:setPosition(posX,posY)

    posY = posY + myLb:getContentSize().height
    
    local function showMyTicket( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwMySDialog"
        local td = acBbwMySDialog:new()
        td:init(self.layerNum+1)
    end
    local myIcon = LuaCCSprite:createWithSpriteFrameName("ac_bbw_icon1.png",showMyTicket)
    myIcon:setAnchorPoint(ccp(0.5,0))
    bottomBg:addChild(myIcon)
    myIcon:setPosition(ccp(posX,posY))
    myIcon:setTouchPriority(-(self.layerNum-1)*20-5)
    
    local taskSelectBg = CCSprite:createWithSpriteFrameName("ac_bbw_taskBox_new2.png")
    taskSelectBg:setAnchorPoint(ccp(0.5,0.5))
    bottomBg:addChild(taskSelectBg,2)
    taskSelectBg:setOpacity(0)

    local len = acBbwVoApi:getTaskListSize()
    local taskSpace = leftW / len
    local taskX,taskY = taskSpace * 0.5,40
    local taskBgCenterY = 0
    
    local function buyCallBack()
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bbw_LotterySuccess"),30)
        self:resetDm()
        self:update()
    end
    local function sureToBuy()
        if self.selectedTaskIndex > 0 then
            local taskCfg = acBbwVoApi:getTaskCfgByIndex(self.selectedTaskIndex)
            if taskCfg then
                if taskCfg.cost>playerVoApi:getGems() then --金币不足
                    GemsNotEnoughDialog(nil,nil,taskCfg.cost-playerVoApi:getGems(),self.layerNum+1,taskCfg.cost)
                else
                    acBbwVoApi:buy(self.selectedTaskIndex,buyCallBack)
                end
            end
            self.selectedTaskIndex = 0
        end
    end
    local function cancelToBuy()
        self.selectedTaskIndex = 0
    end

    local function selectTask(hd,fn,idx)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- print("~~~~~~~~~~self.selectedTaskIndex: ", self.selectedTaskIndex, idx)
        if self.selectedTaskIndex > 0 then
            do return end
        end
        local taskCfg = acBbwVoApi:getTaskCfgByIndex(idx)
        if taskCfg then
            self.selectedTaskIndex = idx
            local function checkIfToBuy()
                taskSelectBg:stopAllActions()
                taskSelectBg:setOpacity(0)
                if acBbwVoApi:checkIsRankRewardTime() == true then
                    self.selectedTaskIndex = 0
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_kuangnuzhishi_endToReward"),30)
                else
                    if acBbwVoApi:getTaskLeftNum() > 0 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToBuy,getlocal("dialog_title_prompt"),getlocal("ac_bbw_LotteryTip",{taskCfg.cost,getlocal("ac_bbw_task"..idx)}),nil,self.layerNum+1,nil,nil,cancelToBuy)
                    else
                        self.selectedTaskIndex = 0
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bbw_LotteryMaxTip"),30)
                    end
                end
            end
            taskSelectBg:setPosition(ccp(taskSpace * 0.5 + (idx-1) * taskSpace,taskBgCenterY))
            local acArr=CCArray:create()
            acArr:addObject(CCFadeIn:create(0.3))
            acArr:addObject(CCFadeOut:create(0.3))
            acArr:addObject(CCCallFuncN:create(checkIfToBuy))
            local seq=CCSequence:create(acArr)
            taskSelectBg:runAction(seq)
        end
    end

    local taskCfg
    for i=1,len do
        taskCfg = acBbwVoApi:getTaskCfgByIndex(i)
        if taskCfg then
            local taskBg = LuaCCSprite:createWithSpriteFrameName("ac_bbw_taskBox_new1.png",selectTask)
            if taskBgCenterY == 0 then
                taskBgCenterY = taskY+taskBg:getContentSize().height*0.5
            end
            taskBg:setAnchorPoint(ccp(0.5,0.5))
            taskBg:setPosition(ccp(taskX,taskBgCenterY))
            bottomBg:addChild(taskBg,1)
            taskBg:setTag(i)
            taskBg:setTouchPriority(-(self.layerNum-1)*20-6)

            local taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_taskNew_"..i..".png")
            taskIcon:setAnchorPoint(ccp(0.5,0.5))
            taskIcon:setPosition(ccp(taskX,taskBgCenterY))
            bottomBg:addChild(taskIcon,3)
            
            local gemIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            gemIcon:setAnchorPoint(ccp(1,0.5))
            gemIcon:setPosition(ccp(taskX-10,taskY-15))
            bottomBg:addChild(gemIcon)

            local lbPrice=GetTTFLabel(tostring(taskCfg.cost),fontSize)
            lbPrice:setAnchorPoint(ccp(0,0.5))
            lbPrice:setPosition(gemIcon:getPositionX()+5,gemIcon:getPositionY())
            bottomBg:addChild(lbPrice)
            taskX = taskX + taskSpace
        end
    end


    local clipperY = bottomBg:getPositionY() + bottomBg:getContentSize().height
    local clipperH = G_SH - 250 - clipperY --allTip:getPositionY() - allTip:getContentSize().height - clipperY
    self.dmBgSize = CCSizeMake(G_SW,clipperH)
    local dmBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    dmBg:setContentSize(self.dmBgSize)
    dmBg:setAnchorPoint(ccp(0,0))
    dmBg:setPosition(ccp(0, 0))
    dmBg:setTag(11)
    dmBg:setOpacity(0)

    -- 添加遮罩层
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_SW,clipperH))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,clipperY)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(G_SW,clipperH),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(dmBg)
    self.bgLayer:addChild(clipper, 2)
    clipper:setTag(101)

    self.dmSpTb = {}
    self.dmIntervals = 1
    self:resetDm()

    local function createDmSpFun()
        -- self.selectedTabIndex == 1 and
        if self.dmIndex and (self.dmAddTs== nil or (self.dmAddTs and base.serverTime >= self.dmAddTs + self.dmIntervals)) then
            -- print("~~~~~~~tick~~~~~~2")
            self.dmAddTs = base.serverTime
            self:createDmSp()
        end
    end 
    self.dmTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(createDmSpFun,self.dmIntervals,false)
end

function acBbwTab1:createDmSp()
    -- print("~~~~~~~~~~~createDmSp~~~~~~~1: ", self.dmIndex)
    if self.bgLayer == nil or self.dmIndex == nil then
        do return end
    end
    local clipper = tolua.cast(self.bgLayer:getChildByTag(101),"CCClippingNode")
    if clipper == nil then
        do return end
    end
    local dmBg = tolua.cast(clipper:getChildByTag(11),"LuaCCScale9Sprite")
    if dmBg == nil then
        do return end
    end
    local dmData = acBbwVoApi:getDmTbByIndex(self.dmIndex)
    -- print("~~~~~~~~~~~createDmSp~~~~~~~2: ")
    if dmData then
        -- G_dayin(dmData)
        local uid = dmData[1] or 0
        local uName = dmData[2] or ""
        local taskIndex = dmData[3] or 1
        local pic = dmData[4] or playerVoApi:getDefaultPic(1)
        local apic = dmData[5] or ""
        local bpic = dmData[6] or ""
        local isMy = false
        if uid == playerVoApi:getUid() then
            isMy = true
        end
        local cellBgH = G_getLS(80,100)
        local bgPic
        if isMy then
            bgPic = "ac_bbw_new_dm2.png"
        else
            bgPic = "ac_bbw_new_dm1.png"
        end
        local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName(bgPic, CCRect(34, 32, 1, 1),function ( ... ) end)
        cellBg:setContentSize(CCSizeMake(G_getLS(300,400),cellBgH))
        dmBg:addChild(cellBg)

        local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{apic,bpic},"Icon_BG.png",nil,uid)
        playerPic:setAnchorPoint(ccp(0.5,0.5))
        cellBg:addChild(playerPic)

        -- 玩家名字
        local nameLb = GetTTFLabel(uName,G_t4)
        nameLb:setAnchorPoint(ccp(0,1))
        cellBg:addChild(nameLb)

        local contentLabel=GetTTFLabel(getlocal("ac_bbw_lotteryDesc",{getlocal("ac_bbw_task"..taskIndex)}),G_getLS(20,16))
        if contentLabel:getContentSize().width > cellBg:getContentSize().width-90 then
            contentLabel = GetTTFLabelWrap(getlocal("ac_bbw_lotteryDesc",{getlocal("ac_bbw_task"..taskIndex)}),G_getLS(20,16),CCSizeMake(cellBg:getContentSize().width-90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        end
        contentLabel:setAnchorPoint(ccp(0,0))
        cellBg:addChild(contentLabel)

        if isMy == true then
            nameLb:setColor(G_subTitleColor)
            contentLabel:setColor(G_subTitleColor)
        else
            nameLb:setColor(ccc3(250,240,175))
            contentLabel:setColor(ccc3(250,240,175))            
        end

        local pngNumCfg = {9,16,12,12}
        local taskIcon = CCSprite:createWithSpriteFrameName("ac_bbw_taskNew_"..taskIndex..".png")
        cellBg:addChild(taskIcon)
        taskIcon:setTag(1)

        if self.dmDirect == 1 then
            playerPic:setPosition(ccp(cellBg:getContentSize().width+45,cellBgH*0.5))
            cellBg:setAnchorPoint(ccp(1,0))
            cellBg:setPosition(ccp(self.dmBgSize.width-105,-cellBgH))
            
            nameLb:setPosition(ccp(cellBg:getContentSize().width-nameLb:getContentSize().width-15,cellBgH-10))
            contentLabel:setPosition(CCPointMake(cellBg:getContentSize().width-contentLabel:getContentSize().width-15,10))

            taskIcon:setAnchorPoint(ccp(0,0.5))
            taskIcon:setPosition(ccp(0,cellBgH*0.5))
        else
            playerPic:setPosition(ccp(-45,cellBgH*0.5))
            cellBg:setAnchorPoint(ccp(0,0))
            cellBg:setPosition(ccp(105,-cellBgH))

            nameLb:setPosition(ccp(15,cellBgH-10))
            contentLabel:setPosition(CCPointMake(15,10))
            taskIcon:setAnchorPoint(ccp(1,0.5))
            taskIcon:setPosition(ccp(cellBg:getContentSize().width,cellBgH*0.5))
        end

        local function onMoveEnd()
            if cellBg then
                local taskIcon = tolua.cast(cellBg:getChildByTag(1),"CCSprite")
                if taskIcon then
                    taskIcon:stopAllActions()
                end
                cellBg:stopAllActions()
                cellBg:removeFromParentAndCleanup(true)
                cellBg = nil
                table.remove(self.dmSpTb,1)
            end
        end
        local moveTo = CCMoveTo:create(5,ccp(cellBg:getPositionX(),self.dmBgSize.height))
        local callFunc=CCCallFunc:create(onMoveEnd)
        local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
        cellBg:runAction(seq)
        table.insert(self.dmSpTb,cellBg)
        if self.dmIndexReset == 0 and self.dmIndex < acBbwVoApi:getDmTbBySize() then
            self.dmIndex = self.dmIndex + 1
        else
            self.dmIndex = 1
            self.dmIndexReset = 0 
        end
        if self.dmDirect == 0 then
            self.dmDirect = 1
        else
            self.dmDirect = 0
        end
    end
end

function acBbwTab1:resetDm()
    --从最新开始弹幕
    if acBbwVoApi:getDmTbBySize() > 0 then
        if self.dmIndex then
            self.dmIndexReset = 1
        else
            self.dmIndex = 1
        end
    end
end

function acBbwTab1:update()
    if self.bgLayer then
        local taskTip = tolua.cast(self.bgLayer:getChildByTag(12),"CCLabelTTF")
        if taskTip then
            taskTip:setString(getlocal("ac_bbw_tip",{acBbwVoApi:getTaskNum(),acBbwVoApi:taskGetLimit()}))
        end
    end
end

function acBbwTab1:dispose()
    G_rj("public/acBbw/acBbw_banner.jpg")
    G_rj("public/acBbw/acBbw_bkg.jpg")
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end