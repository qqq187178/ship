acNqctRewardSDialog=smallDialog:new()

function acNqctRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.showReward = nil
    self.cellHTb = {}
    self.singleNum = 4
    self.lineH = 210
    spriteController:addPlist("public/acEaster2021/acEaster2021.plist")
    spriteController:addTexture("public/acEaster2021/acEaster2021.pvr.ccz")
    spriteController:addPlist("public/acGroupImages/acGroup_WY2022.plist")
    spriteController:addTexture("public/acGroupImages/acGroup_WY2022.pvr.ccz")
    return nc
end

function acNqctRewardSDialog:init(titleStr,desStr,btnStr,btnCallBack,layerNum)
    self.layerNum=layerNum
    self.btnCallBack = btnCallBack

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=600, 550
    self.cellH = 300
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local nameLb=GetTTFLabelWrap(titleStr,G_t2,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLb:setPosition(bgWidth * 0.5,bgHeight-23)
    self.bgLayer:addChild(nameLb)
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if btnCallBack then
            self:close()
        end
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(bgWidth-closeBtnItem:getContentSize().width,bgHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 56

    local descLb=GetTTFLabelWrap(desStr,20,CCSizeMake(bgWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(bgWidth * 0.5,tvHeight)
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_orangeBtnColor)

    tvHeight = tvHeight - descLb:getContentSize().height - 10

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight-100))
    tvBg:setPosition(ccp(bgWidth * 0.5,100))
    self.bgLayer:addChild(tvBg)
    
    local function tvCallBack(...)
        return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,tvHeight-100),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local function doHandler()
        PlayEffect(audioCfg.mouseClick)
        if btnCallBack then
            self:close()
        end
    end
    local doItem=GetButtonItem("ac_common_btn7.png","ac_common_btn8.png","ac_common_btn7.png",doHandler,nil,btnStr,G_getLS(20,18))
    local doMenu=CCMenu:createWithItem(doItem)
    doMenu:setPosition(ccp(bgWidth*0.5,50))
    doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(doMenu)
    doItem:setEnabled(true)

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            if btnCallBack then
                btnCallBack()
                self:close()
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function acNqctRewardSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local cellH = self.cellH
        return  CCSizeMake(self.bgLayer:getContentSize().width,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        local cellH = self.cellH
        cell:autorelease()

        self.data = {
            {key = "jntt", name = "activity_jntt_title_v11", icon = "ac_2022WY_jntt.png"}, -- 金牛踏蹄配置5
            {key = "xsnd", name = "activity_xsnd_title_v10", icon = "ac_2022WY_xsnd.png"}, -- 小试牛刀配置5
            {key = "nqct", name = "activity_nqct_title", icon = "ac_2022WY_nqct.png"}, -- 牛气冲天配置5
            {key = "sznczfl", name = "ac_sznczfl_title_v8", icon = "ac_2022WY_sznczfl.png"}, -- 三周年充值返利配置4
            {key = "zzjx2", name = "activity_zzjx2_title_v14", icon = "ac_2022WY_zzjx2.png"}, -- 至臻精选2配置7
            {key = "mrdlzx", name = "activity_mrdlzx_title", icon = "ac_frnd21_mrdlzx.png"}, -- 每日登陆自选配置2
            {key = "hdlz", name = "activity_hdlz_title_v8", icon = "ac_frnd21_hdlz.png"}, -- 环岛龙舟配置8
        }

        local scale = 0.8

        local function closeCallFunc()
            if self.btnCallBack then
                self.btnCallBack()
                self:close()
            end
        end
        local function openJntt()
            local acVo = activityVoApi:getActivityVo("jntt")
            local voApi = activityVoApi:getVoApiByType("jntt")
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            acJnttVoApi:showDialog(self.layerNum + 1, closeCallFunc)
            closeCallFunc()
        end
        local btnJntt = G_addBtn(cell, self.layerNum, ccp(40, cellH-5), " ", self.data[1].icon, self.data[1].icon, openJntt, {anchorCcp=ccp(0, 1),scale=scale})
        G_addLb(btnJntt, ccp(G_getW(btnJntt)/2,35), getlocal(self.data[1].name), G_getLS(20,14), {anchorCcp=ccp(0.5, 1),scale=1/scale})

        local function openXsnd()
            local acVo = activityVoApi:getActivityVo("xsnd")
            local voApi = activityVoApi:getVoApiByType("xsnd")
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            acXsndVoApi:showDialog(self.layerNum + 1)
            closeCallFunc()
        end
        local btnXsnd = G_addBtn(cell, self.layerNum, ccp(self.bgLayer:getContentSize().width/2, cellH-5), " ", self.data[2].icon, self.data[2].icon, openXsnd, {anchorCcp=ccp(0.5, 1),scale=scale})
        G_addLb(btnXsnd, ccp(G_getW(btnXsnd)/2,35), getlocal(self.data[2].name), G_getLS(20,14), {anchorCcp=ccp(0.5, 1),scale=1/scale})

        -- local function openhdlz()
        --     local acVo = activityVoApi:getActivityVo("hdlz")
        --     local voApi = activityVoApi:getVoApiByType("hdlz")
        --     if acVo and acVo.acCfg then
        --         if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
        --             smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
        --             do return end
        --         end
        --     end
        --     if (acVo == nil or activityVoApi:isStart(acVo) == false) then
        --         smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
        --         return
        --     end
        --     acHdlzVoApi:showDialog(self.layerNum + 1,"activity_hdlz_title_v8")
        --     closeCallFunc()
        -- end
        -- local btnHdlz = G_addBtn(cell, self.layerNum, ccp(self.bgLayer:getContentSize().width/2, cellH-5), " ", "ac_dwhdlz_icon.png", "ac_dwhdlz_icon.png", openhdlz, {anchorCcp=ccp(0.5, 1)})
        -- G_addLb(btnHdlz, ccp(G_getW(btnHdlz)/2,-10), getlocal("activity_hdlz_title_v8"), G_getLS(20,16), {anchorCcp=ccp(0.5, 1)})

        local function openZzjx2()
            local acVo = activityVoApi:getActivityVo("zzjx2")
            local voApi = activityVoApi:getVoApiByType("zzjx2")
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            acZzjx2VoApi:showDialog(self.layerNum + 1, closeCallFunc)
            closeCallFunc()
        end
        local btnZzjx2 = G_addBtn(cell, self.layerNum, ccp(self.bgLayer:getContentSize().width - 40, cellH-5), " ", self.data[5].icon, self.data[5].icon, openZzjx2, {anchorCcp=ccp(1, 1),scale=scale})
        G_addLb(btnZzjx2, ccp(G_getW(btnZzjx2)/2,35), getlocal(self.data[5].name), G_getLS(20,14), {anchorCcp=ccp(0.5, 1),scale=1/scale})

        local function openHby()
            local acVo = activityVoApi:getActivityVo("hby")
            local voApi = activityVoApi:getVoApiByType("hby")
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            acHbyVoApi:showMainDialog(self.layerNum + 1)
            closeCallFunc()
        end
        local btnHby = G_addBtn(cell, self.layerNum, ccp(self.bgLayer:getContentSize().width/3, cellH-190), " ", "redBag_icon.png", "redBag_icon.png", openHby, {anchorCcp=ccp(0.5, 1)})--73*93
        G_addLb(btnHby, ccp(G_getW(btnHby)/2,-15), getlocal("ac_hby_title"), G_getLS(20,16), {anchorCcp=ccp(0.5, 1)})

        local function openQghd()
            local acVo = activityVoApi:getActivityVo("qghd")
            local voApi = activityVoApi:getVoApiByType("qghd")
            if acVo and acVo.acCfg then
                if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {acVo.acCfg.levelLimit}), 30)
                    do return end
                end
            end
            if (acVo == nil or activityVoApi:isStart(acVo) == false) then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                return
            end
            acQghdVoApi:showMainDialog(self.layerNum + 1)
            closeCallFunc()
        end
        local btnQghd = G_addBtn(cell, self.layerNum, ccp(self.bgLayer:getContentSize().width/3*2, cellH-170), " ", "ac_qghd_enterIcon.png", "ac_qghd_enterIcon.png", openQghd, {anchorCcp=ccp(0.5, 1)})--120*120
        G_addLb(btnQghd, ccp(G_getW(btnQghd)/2,-10), getlocal("ac_qghd_title"), G_getLS(20,16), {anchorCcp=ccp(0.5, 1)})
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acNqctRewardSDialog:dispose()
    self.showReward = nil
    self.cellHTb = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
    spriteController:removePlist("public/acEaster2021/acEaster2021.plist")
    spriteController:removeTexture("public/acEaster2021/acEaster2021.pvr.ccz")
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


