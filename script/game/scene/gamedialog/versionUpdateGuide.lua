
versionUpdateGuide = smallDialog:new()

function versionUpdateGuide:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function versionUpdateGuide:init(layerNum, parent, isNewVersion, isShowGuide)
    self.layerNum = layerNum
    self.parent = parent
    self.isNewVersion = isNewVersion
    self.isShowGuide = isShowGuide
    
    self:initCommon()
end

function versionUpdateGuide:initCommon()
    local layerNum = self.layerNum
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png", CCRect(168, 86, 10, 10), touchHander)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(540, 700)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    -- 背景遮罩
    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png", CCRect(168, 86, 10, 10), touchHander)
    dialogBg:setContentSize(self.bgSize)
    dialogBg:setPosition(self.dialogLayer:getPositionX() + self.bgSize.width / 2, self.dialogLayer:getPositionY() + self.bgSize.height / 2)
    self.bgLayer:addChild(dialogBg)
    self.container = dialogBg
    
    -- -- 关闭按钮
    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     if closeCallBack then
    --        closeCallBack()
    --     end
    
    --     return self:close()
    -- end
    -- local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    -- closeBtnItem:setPosition(0,0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    -- self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    -- self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    -- self.bgLayer:addChild(self.closeBtn)
    
    -- 标题
    -- local titleLb=GetTTFLabel(getlocal("version_update_guide_title"),30)
    -- titleLb:setAnchorPoint(ccp(0.5,0.5))
    -- titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-titleLb:getContentSize().height/2-25))
    -- self.bgLayer:addChild(titleLb,2)
    
    self:initVersionUpdateGuide(layerNum, self.isNewVersion, false);
end

function versionUpdateGuide:initVersionUpdateGuide(layerNum, isNewVersion, isEnforce)
    local layerNum = self.layerNum
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banbenImage.plist")
    local function closePanel()
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/banbenImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/banbenImage.pvr.ccz")
        self:close()
    end
    local function nilFun()
    end
    local dialogBgWidth = 540
    local dialogBgCenterX = 270
    
    dialogBg = self.container
    
    -- print_r(base.versionreward)
    local reward = base.versionreward--{u={{honors=50,index=1}},p={{p19=1,index=2},{p47=1,index=3},{p31=1,index=4},{p2=1,index=5},}}
    -- if playerCfg.back then
    --     if playerCfg.back.backReward and playerCfg.back.backReward.reward then
    --         reward = playerCfg.back.backReward.reward
    --     end
    -- end
    -- local award=FormatItem(reward) or {}
    local award = {}
    for k, v in pairs(reward) do
        local obj = FormatItem(v)[1]
        table.insert(award, obj)
    end
    -- print_r(award)
    
    local statY = 60
    local bottomMenu = CCMenu:create()
    local function rightHandler()
        PlayEffect(audioCfg.mouseClick)
        if isNewVersion == true then
            local function callback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    local award = {}
                    for k, v in pairs(sData.data.reward) do
                        local obj = FormatItem(v)[1]
                        table.insert(award, obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                    G_showRewardTip(award, true)
                end
            end
            socketHelper:getVersionUpdateReward(G_Version, callback)
            closePanel()
        else
            local function onConfirm(...)
                local tmpTb = {}
                tmpTb["action"] = "openUrl"
                tmpTb["parms"] = {}
                if(platCfg["platCfgVersionUpdateUrl"][G_curPlatName()])then
                    tmpTb["parms"]["url"] = platCfg["platCfgVersionUpdateUrl"][G_curPlatName()]
                elseif G_curPlatName()=="9003001" then
                    local thetmpTb={}
                    thetmpTb["action"]="getChannel"
                    local thecjson=G_Json.encode(thetmpTb)
                    local channelid = G_accessCPlusFunction(thecjson)
                    tmpTb["parms"]["url"] = "http://download-pt.kkk5.com/yunying/cjjd/20180928/SuperOfFleet_"..channelid..".apk"
                else
                    tmpTb["parms"]["url"] = platCfg["platCfgUpdateUrl"][G_curPlatName()]--"https://itunes.apple.com/cn/app/%E8%B6%85%E7%BA%A7%E8%88%B0%E9%98%9F-%E6%88%98%E4%BA%89%E7%AD%96%E7%95%A5%E6%89%8B%E6%B8%B8/id1181296480?mt=8"
                end
                local cjson = G_Json.encode(tmpTb)
                G_accessCPlusFunction(cjson)
            end
            if(self.isShowGuide == true)then
                local function cancleCallBack(...)
                    PlayEffect(audioCfg.mouseClick)
                    require "luascript/script/game/scene/gamedialog/versionMigrateDialog"
                    local td = versionMigrateDialog:new(1)
                    local tbArr = {}
                    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("version_update_guide_title_btn_how"), false, layerNum + 1)
                    sceneGame:addChild(dialog, layerNum + 1)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("version_update_guide_title_update"), nil, layerNum + 1, nil, nil, cancleCallBack, getlocal("banben_reload"), getlocal("version_update_guide_title_btn_how_lite"), true)
            else
                onConfirm()
            end
        end
    end
    local buttonStr, rewardStr, descStr
    if isNewVersion == true then
        buttonStr = getlocal("daily_scene_get")
        rewardStr = getlocal("version_update_guide_title_reward_new")
        descStr = getlocal("version_update_guide_title_text_new")
    else
        buttonStr = getlocal("banben_reload")
        rewardStr = getlocal("version_update_guide_title_reward_old")
        descStr = getlocal("version_update_guide_title_text_old")
        if G_curPlatName()=="9003001" then
            descStr = "为了优化游戏品质，我们更新了《超级舰队》客户端，请牢记您的区服以及您的账号密码信息！如有疑问，请联系客服，感谢您的配合！"
        end
        if isEnforce ~= true then
            local function gameHandler(...)
                PlayEffect(audioCfg.mouseClick)
                local function onConfirm(...)
                    closePanel()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("version_update_guide_title_no_update"), nil, layerNum + 1)
            end
            local gameItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", gameHandler, 2, getlocal("banben_gameBtnTxt"), 25)
            bottomMenu:addChild(gameItem)
        end
    end
    
    local rightItem = GetButtonItem("banben_btn.png", "banben_btnDown.png", "banben_btnDown.png", rightHandler, 2, buttonStr, 25)
    bottomMenu:addChild(rightItem)
    bottomMenu:alignItemsHorizontallyWithPadding(30)
    bottomMenu:setPosition(ccp(dialogBgCenterX, statY))
    bottomMenu:setTouchPriority(-(layerNum - 1) * 20 - 3)
    dialogBg:addChild(bottomMenu)
    
    statY = statY + 50
    
    if award ~= nil then
        local len = SizeOfTable(award)
        local iconSize = 90
        local rewardTv
        local tvWidth = 120 * len
        local moveF = false
        if tvWidth > dialogBg:getContentSize().width - 40 then
            tvWidth = dialogBg:getContentSize().width - 40
            moveF = true
        end
        local function eventHandler(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return len
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(120, iconSize)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                local function isShowInfo()
                    
                end
                local icon = G_getItemIcon(award[idx + 1], iconSize, true, layerNum, rewardTv, nil, nil, nil, nil, true)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(ccp(60, iconSize / 2))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(layerNum - 1) * 20 - 2)
                cell:addChild(icon)
                icon:setTag(idx + 1)
                return cell
            elseif fn == "ccTouchBegan" then
                isTvMoved = false
                return true
            elseif fn == "ccTouchMoved" then
                isTvMoved = true
            elseif fn == "ccTouchEnded" then
                
            end
        end
        local function callback(...)
            return eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callback)
        rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(tvWidth, iconSize + 20), nil)
        rewardTv:setPosition(ccp((dialogBg:getContentSize().width - tvWidth) / 2, statY))
        if moveF == true then
            rewardTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
        end
        dialogBg:addChild(rewardTv, 2)
        rewardTv:setMaxDisToBottomOrTop(120)
        
        local leftMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), nilFun)
        leftMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth) / 2, iconSize + 20))
        leftMask:setAnchorPoint(ccp(1, 0))
        leftMask:setPosition(dialogBg:getContentSize().width / 2 - tvWidth / 2, statY + 10)
        dialogBg:addChild(leftMask, 3)
        leftMask:setTouchPriority(-(layerNum - 1) * 20 - 5)
        leftMask:setIsSallow(true)
        leftMask:setOpacity(0)
        
        local rightMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), nilFun)
        rightMask:setContentSize(CCSizeMake((G_VisibleSizeWidth - tvWidth) / 2, iconSize + 20))
        rightMask:setAnchorPoint(ccp(0, 0))
        rightMask:setPosition(dialogBg:getContentSize().width / 2 + tvWidth / 2, statY + 10)
        dialogBg:addChild(rightMask, 4)
        rightMask:setTouchPriority(-(layerNum - 1) * 20 - 5)
        rightMask:setIsSallow(true)
        rightMask:setOpacity(0)
        
        statY = statY + iconSize + 50
    end
    
    if isNewVersion ~= true then
        
    end
    local rewardLb = GetTTFLabelWrap(rewardStr, 25, CCSizeMake(dialogBgWidth - 60, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    rewardLb:setAnchorPoint(ccp(0, 0))
    rewardLb:setPosition(ccp(30, statY))
    dialogBg:addChild(rewardLb, 2)
    -- rewardLb:setColor(G_ColorYellowPro)
    statY = statY + rewardLb:getContentSize().height + 20
    
    if isNewVersion ~= true and self.isShowGuide == true then
        local function helpHandler()
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/versionMigrateDialog"
            local td = versionMigrateDialog:new(1)
            local tbArr = {}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("version_update_guide_title_btn_how"), false, layerNum + 1)
            sceneGame:addChild(dialog, layerNum + 1)
        end
        --local helpItem=GetButtonItem("banben_btnBig.png","banben_btnBigDown.png","banben_btnBigDown.png",helpHandler,2,getlocal("banben_helpBtnTxt"),25)
        local helpItem = GetButtonItem("banben_btn.png", "banben_btnDown.png", "banben_btn.png", helpHandler, 2, getlocal("version_update_guide_title_btn_how"), 25)
        local helpMenu = CCMenu:createWithItem(helpItem)
        helpMenu:setPosition(ccp(dialogBgCenterX, statY + helpItem:getContentSize().height / 2))
        helpMenu:setTouchPriority(-(layerNum - 1) * 20 - 3);
        dialogBg:addChild(helpMenu)
        
        statY = statY + helpItem:getContentSize().height + 20
    end
    
    local function shapeDiaTouch()
        
    end
    local spriteShapeDialog = LuaCCScale9Sprite:createWithSpriteFrameName("banben_txtBg.png", CCRect(24, 24, 2, 2), shapeDiaTouch);
    spriteShapeDialog:setAnchorPoint(ccp(0.5, 1))
    spriteShapeDialog:setContentSize(CCSizeMake(520, dialogBg:getContentSize().height - 90 - statY))
    spriteShapeDialog:setPosition(dialogBgCenterX, dialogBg:getContentSize().height - 90)
    dialogBg:addChild(spriteShapeDialog, 2)
    
    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(dialogBgWidth / lineTop:getContentSize().width)
    lineTop:setPosition(dialogBgCenterX, statY)
    dialogBg:addChild(lineTop)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(spriteShapeDialog:getContentSize().width - 60, spriteShapeDialog:getContentSize().height - 20), descStr, 25, kCCTextAlignmentLeft)
    desTv:setPosition(ccp(30, 10))
    spriteShapeDialog:addChild(desTv, 1)
    desTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(50)
    
    local titleStr
    if isNewVersion == true then
        titleStr = getlocal("version_update_guide_title_new")
    else
        titleStr = getlocal("version_update_guide_title_old")
    end
    local titleLb = GetTTFLabel(titleStr, 32)
    titleLb:setPosition(ccp(dialogBgCenterX, dialogBg:getContentSize().height - 45))
    dialogBg:addChild(titleLb)
    
    -- self.container:setPosition(getCenterPoint(sceneGame))
    -- sceneGame:addChild(self.container,layerNum+1)
    -- self:show()
end

function versionUpdateGuide:dispose()
    self = nil
end

