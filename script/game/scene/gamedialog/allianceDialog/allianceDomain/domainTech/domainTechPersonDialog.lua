-- 军团海域 核心科技
domainTechPersonDialog=commonDialog:new()

function domainTechPersonDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.operateList = {}

    spriteController:addPlist("public/domainTech/domainTechImage.plist")
    spriteController:addTexture("public/domainTech/domainTechImage.pvr.ccz")
	return nc
end

function domainTechPersonDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function domainTechPersonDialog:dispose()

    if self.quickSD and self.quickSD.close then
        self.quickSD:close()
    end

    G_displayAllCommonDialog()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    spriteController:removePlist("public/domainTech/domainTechImage.plist")
    spriteController:removeTexture("public/domainTech/domainTechImage.pvr.ccz")
end

function domainTechPersonDialog:initTableView()

    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/domainTech/domainTech_personBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    self.bgLayer:addChild(jpgBgSp)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("domainTech_black.png",CCRect(5,5,2,2),function()end)
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(G_VisibleSizeWidth/2,jpgBgSp:getPositionY()-jpgBgSp:getContentSize().height)
    self.bgLayer:addChild(blackBg)

    local btnNum = 3
    if omegaTeamVoApi:isOpen() == true then
        btnNum = btnNum + 1
    end

    local function operateHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function closeCallBack()
            for k=1, btnNum do
                if self.operateList[k] then
                    local child = self.operateList[k]:getChildByTag(757)
                    if child then
                        if k==3 then
                            if domainTechVoApi:checkEquipHasCanUpgrade()==false then
                                if child then
                                    child:removeFromParentAndCleanup(true)
                                    child = nil
                                end
                            end
                        elseif k == 4 then -- 欧米伽小队排行奖励红点提示移除的逻辑
                            if omegaTeamVoApi:checkLocalHasReward() == false then -- 没有可领的奖励
                                if child then
                                    child:removeFromParentAndCleanup(true)
                                    child = nil
                                end
                            end
                        else
                            if domainTechVoApi:checkTechHasCanUpgrade(k)==false then
                                if child then
                                    child:removeFromParentAndCleanup(true)
                                    child = nil
                                end
                            end
                        end
                    end
                end
            end
        end
        if tag == 4 then
            if omegaTeamVoApi:isCanEnter(true) == true then
                -- 现在是周几
                local weekDay = G_getFormatWeekDay(base.serverTime)
                local beginDay = omegaTeamVoApi:getOmegaTeamCfg("rewardTime")

                local function openDialog()
                    omegaTeamVoApi:showLastWeekRankInfoDialog(self.layerNum + 3, closeCallBack)
                end
                local function reqEnd()
                    if weekDay < beginDay then -- 本周五之前用上周的排行数据
                        omegaTeamVoApi:socketGetLastWeekHurtRankData(openDialog)
                    else -- 这周的排行数据
                        omegaTeamVoApi:socketGetHurtRankData(openDialog)
                    end
                end
                -- 先初始化 （排行奖励是否领取在这）
                omegaTeamVoApi:requestInit(reqEnd)
            end
        else
            domainTechVoApi:showPersonFunctionDialog(self.layerNum+1,tag,closeCallBack)
        end
        
    end

    local operateMenu = CCMenu:create()
    local posXTb = {30+100,G_VisibleSizeWidth-25-100,G_VisibleSizeWidth/2, G_VisibleSizeWidth/2}
    local posYTb = {G_VisibleSizeHeight-83-425-100+2,G_VisibleSizeHeight-83-425-100+2,G_VisibleSizeHeight-83-195-104+4, G_SH-83-625-100+2}
    
    local function addDownSp(parent,flag,bType)
        local downSp = nil
        if flag==1 then
            downSp = CCSprite:createWithSpriteFrameName("domainTech_treeBtn"..bType.."2.png")
        else
            downSp = GraySprite:createWithSpriteFrameName("domainTech_treeBtn"..bType.."2.png")
        end
        downSp:setPosition(getCenterPoint(parent))
        parent:addChild(downSp,-1)

        parent:setPosition(parent:getContentSize().width*0.19,parent:getContentSize().height*0.186)
    end

    local function addAction(parent,flag,direct)
        local actionSp1 = CCSprite:createWithSpriteFrameName("domainTech_circle"..flag..".png")
        actionSp1:setPosition(getCenterPoint(parent))
        parent:addChild(actionSp1)

        local acRotate = CCRotateBy:create(0.75,90*direct)
        local acRepeat = CCRepeatForever:create(acRotate)
        actionSp1:runAction(acRepeat)
    end

    for k=1,btnNum do

        local selectN = CCSprite:createWithSpriteFrameName("domainTech_treeBtn"..k.."2.png")
        local selectS = CCSprite:createWithSpriteFrameName("domainTech_treeBtn"..k.."1.png")
        local selectD = GraySprite:createWithSpriteFrameName("domainTech_treeBtn"..k.."1.png")

        if k == 3 then
            addAction(selectN,3,1)
            addAction(selectN,4,-1)
            addAction(selectS,3,1)
            addAction(selectS,4,-1)
        elseif k == 4 then
            addAction(selectN,1,1)
            addAction(selectN,2,-1)
            addAction(selectS,1,1)
            addAction(selectS,2,-1)
        else
            addDownSp(selectS,1,k)
            addDownSp(selectD,2,k)

            addAction(selectN,1,1)
            addAction(selectN,2,-1)
            addAction(selectS,1,1)
            addAction(selectS,2,-1)
        end
               
        local operateItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        operateItem:registerScriptTapHandler(operateHandler)
        operateItem:setAnchorPoint(ccp(0.5,0.5))
        operateItem:setPosition(posXTb[k], posYTb[k])
        operateMenu:addChild(operateItem)
        operateItem:setTag(k)
        self.operateList[k] = operateItem

        if k==3 then
            if domainTechVoApi:checkEquipHasCanUpgrade()==true then
                G_addIconRedTipSp(operateItem,nil,ccp(operateItem:getContentSize().width-30,operateItem:getContentSize().height-40))
            end
        elseif k == 4 then
            if omegaTeamVoApi:checkLocalHasReward() == true then
                G_addIconRedTipSp(operateItem,nil,ccp(operateItem:getContentSize().width-30,operateItem:getContentSize().height-40))
            end
        else
            if domainTechVoApi:checkTechHasCanUpgrade(k)==true then
                G_addIconRedTipSp(operateItem,nil,ccp(operateItem:getContentSize().width-45,operateItem:getContentSize().height-45))
            end
        end

        local btnLb = GetTTFLabelWrap(getlocal("domainTech_person_btn"..k),24,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        btnLb:setAnchorPoint(ccp(0.5,0.5))
        if k==3 or k == 4 then
            btnLb:setPosition(operateItem:getContentSize().width/2,0)
        else
            btnLb:setPosition(operateItem:getContentSize().width/2,20)
        end
        operateItem:addChild(btnLb)
    end
    
    operateMenu:setPosition(0,0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(operateMenu)

    self.quickSD = domainTechVoApi:showQuickSmallDialog(self.layerNum+2,self)
end

