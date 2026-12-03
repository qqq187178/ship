
-- 火焰岛 军团伤害排行奖励
fireLandRankRewardSD=smallDialog:new()
function fireLandRankRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 550
    nc.dialogHeight = 800

    spriteController:addPlist("public/allianceDomain/allianceDomainActive.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainActive.pvr.ccz")
    return nc
end

function fireLandRankRewardSD:init(layerNum,parent,params)

    self.layerNum=layerNum
    self.parent = parent
    self.params = params
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
        spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("fireLand_aDmgReward"),G_getLS(22,16))
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    
    local topDescLb = GetTTFLabelWrap(getlocal("fireLand_aDmgRewardDesc"),G_getLS(20,16),CCSizeMake(self.dialogWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0.5,0.5))
    topDescLb:setPosition(self.dialogWidth/2,self.dialogHeight-100)
    dialogBg:addChild(topDescLb)

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,topDescLb:getPositionY()-topDescLb:getContentSize().height/2-10-130))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(self.dialogWidth/2,topDescLb:getPositionY()-topDescLb:getContentSize().height/2-10)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local cellWidth = bgWidth - 12
    local cellHeight = 140
    local rewardList = fireLandVoApi:getConfig("rankRewardList")
    local cellNum = #rewardList

    local listTv
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = rewardList[cellIdx]
            if cellData then

                local backBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ad_activity_cell_bg.png",CCRect(55,15,5,5),function()end)
                backBgSp:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
                backBgSp:setAnchorPoint(ccp(0.5,0.5))
                backBgSp:setPosition(bgWidth/2,cellHeight/2)
                cell:addChild(backBgSp)

                if idx<3 then
                    local headerSp=CCSprite:createWithSpriteFrameName("ad_activity_header_"..(idx+1)..".png")
                    headerSp:setAnchorPoint(ccp(0,1))
                    headerSp:setPosition(0,backBgSp:getContentSize().height)
                    backBgSp:addChild(headerSp,1)
                end

                local myRewardFlag = false -- 此奖励是否为自己的

                local rankStr = ""
                if cellData.rank[1] ~= cellData.rank[2] then
                    rankStr = cellData.rank[1] .. "~" .. cellData.rank[2]
                    if self.params.rank >= cellData.rank[1] and self.params.rank <= cellData.rank[2] then
                        myRewardFlag = true
                    end
                else
                    rankStr = cellData.rank[1]
                    if self.params.rank == cellData.rank[1] then
                        myRewardFlag = true
                    end
                end
                local rankLb =  GetTTFLabelWrap(getlocal("rankOne",{rankStr}),G_getLS(20,16),CCSizeMake(cellWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
                rankLb:setAnchorPoint(ccp(0,0.5))
                rankLb:setPosition(25,backBgSp:getContentSize().height-17)
                backBgSp:addChild(rankLb,2)

                if myRewardFlag == true then
                    local myRewardLb =  GetTTFLabel(getlocal("fireLand_aDmgRewardFlag"),G_getLS(20,16))
                    myRewardLb:setAnchorPoint(ccp(1,0.5))
                    myRewardLb:setPosition(backBgSp:getContentSize().width-rankLb:getPositionX(),rankLb:getPositionY())
                    myRewardLb:setColor(G_ColorEquipGreen)
                    backBgSp:addChild(myRewardLb,2)
                end

                local rewardTb = FormatItem(cellData.reward,nil,true)
                local rewardNum = SizeOfTable(rewardTb)
                for k,v in pairs(rewardTb) do
                    local function checkTv()
                        if listTv and listTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end
                    local iconSp = G_getItemIcon(v,70,true,layerNum+1,checkTv,nil,nil,nil,nil,true,80,18,true,true)
                    iconSp:setAnchorPoint(ccp(0,0.5))
                    iconSp:setPosition(30+(k-1)*110,cellHeight/2-20)
                    iconSp:setTouchPriority(-(layerNum-1)*20-3)
                    backBgSp:addChild(iconSp)
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(bgWidth,bgHeight-10),nil)
    listTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0,5)
    listTv:setMaxDisToBottomOrTop(50)
    self.blackBg:addChild(listTv)

    local function rewardHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if fireLandVoApi:checkShowFireLandIcon()~=3 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fireLand_statusPrompt2"), 28)
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.reward then
                    fireLandVoApi:setADmgRankRewarded()
                    local reward=FormatItem(sData.data.reward)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                    end
                    G_showRewardTip(reward,true)
                    fireLandVoApi:setADmgRankRewardNum(fireLandVoApi:getADmgRankRewardNum()+1)
                end
                self:close()
            end
        end
        socketHelper:fireLandADmgRankReward(requestCallBack,self.params.rank)
    end
    local btnStr = getlocal("daily_scene_get")
    if fireLandVoApi:checkADmgRankRewarded()==true then
        btnStr = getlocal("activity_hadReward")
    end
    local rewardItem=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",rewardHandler,nil,btnStr,G_getLS(22,16))
    rewardItem:setAnchorPoint(ccp(0.5,0.5))
    rewardItem:setPosition(self.dialogWidth/2,45)

    -- 已领取
    if fireLandVoApi:checkADmgRankRewarded()==true then
        rewardItem:setEnabled(false)
    end

    local myReward = fireLandVoApi:getAllianceDmgRankReward(self.params.rank)
    local myRewardNum = SizeOfTable(myReward)
    -- 没有排名没奖励
    if myRewardNum<=0 then
        rewardItem:setEnabled(false)
    end

    if fireLandVoApi:checkShowFireLandIcon()~=3 then -- 非领奖期
        rewardItem:setEnabled(false)
    end

    local hasTimes = fireLandVoApi:getADmgRankRewardNum()
    local maxTimes = fireLandVoApi:getConfig("allianceRewardNums")
    -- 领取次数
    local leftTimesLb = GetTTFLabelWrap(getlocal("ac_jtczyl_lb2",{maxTimes-hasTimes,maxTimes}),G_getLS(20,16),CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftTimesLb:setAnchorPoint(ccp(0.5,0.5))
    leftTimesLb:setPosition(bgWidth/2,rewardItem:getPositionY()+rewardItem:getContentSize().height/2+20)
    dialogBg:addChild(leftTimesLb)

    if (maxTimes-hasTimes)<=0 then
        leftTimesLb:setColor(G_ColorRedFlower)
        rewardItem:setEnabled(false)
    end

    local btnMenu=CCMenu:createWithItem(rewardItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

end

function fireLandRankRewardSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainActive.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainActive.pvr.ccz")
end




