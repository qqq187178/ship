acHdlzTab1=commonDialog:new()

function acHdlzTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acHdlzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.selectTb={}
    self.skinPlist={}
    self.shipIndex = nil
    self:initTableView()
    return self.bgLayer
end

function acHdlzTab1:initTableView()
    local vo=acHdlzVoApi:getAcVo()
    local cfg=vo.acCfg

    local titleW = G_VisibleSizeWidth-40
    if vo and vo.appear and vo.appear == 6 then
        titleW = G_VisibleSizeWidth-10
    end
    local titleH = 150
    
    local backSprie, menuDesc, desLabel = self:addTopContent()

    self.tvH=G_VisibleSizeHeight - 282 - 30
    if vo and vo.appear and vo.appear == 3 then
        self.tvH = self.tvH + 5
    elseif vo and vo.appear and vo.appear == 7 then
        --self.tvH = G_VisibleSizeHeight - 150
        menuDesc:setPosition(ccp(titleW - 50, titleH - 30))
    elseif vo and vo.appear and vo.appear == 8 then
        self.tvH = G_VisibleSizeHeight - G_is5x(150,70)
        menuDesc:setPosition(ccp(titleW - 50, titleH - G_is5x(30,16)))
        desLabel:setPosition(ccp(10, G_is5x(20,45)))
    elseif vo and vo.appear and vo.appear == 9 then
        self.shipIndex = 1
        self.selectBgTb = {}
        self.tvH = G_SH - 150 - G_getH(backSprie)
    elseif vo and vo.appear and vo.appear == 10 then
        self.tvH = G_SH - 155 - G_getH(backSprie)
    elseif vo and vo.appear and vo.appear == 11 then
        self.tvH = G_SH - 155 - G_getH(backSprie)
    elseif vo and vo.appear and vo.appear == 12 then
        self.tvH = G_SH - 155 - G_getH(backSprie)
    elseif vo and vo.appear and (vo.appear >= 13 and vo.appear <= 14) then
        self.tvH = G_SH - 155 - G_getH(backSprie)
    elseif vo.appear >= 15 then
        self.tvH = G_SH - 155
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.tv,1)
end

-- 顶部的活动时间、描述、i
function acHdlzTab1:addTopContent()
    local vo=acHdlzVoApi:getAcVo()
    local cfg=vo.acCfg
    local titleW = G_VisibleSizeWidth-40
    local titleBgPosX = 20
    local lbViewHeight = 60
    if vo and vo.appear and vo.appear == 6 then
        titleW = G_VisibleSizeWidth-10
        titleBgPosX = 5
        lbViewHeight = 80
    end
    local titleH = 150
    -- 背景图
    local backSprie
    if vo.appear == 9 then
        backSprie = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-150), "ac_hdlz_timeBg.jpg", {anchorCcp=ccp(0.5, 1), childNum=2})
    elseif vo.appear >= 10 and vo.appear ~= 16 then
        backSprie = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-155), "ac_hdlz_timeBg_v"..vo.appear..".png", {anchorCcp=ccp(0.5, 1), childNum=2})
    else
        backSprie = G_addScale9Sp(self.bgLayer, ccp(titleBgPosX, G_SH-160), "ac_common_infoBkg2.png", CCRect(50,40,1,1), CCSizeMake(titleW, titleH), {anchorCcp=ccp(0, 1), childNum=2})
    end

    -- 时间
    local descSize = 22
    local tempParam = 20
    if vo and vo.appear and vo.appear == 7 then
        backSprie:setContentSize(CCSizeMake(G_SW, titleH))
        backSprie:setPosition(ccp(0, G_VisibleSizeHeight-160))
        tempParam = 0
        local lb1,lb2 = G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2,G_SH-170), {anchorCcp=ccp(0.5,1),type=1,childNum=5,fsize=G_getLS(20,16)})
        lb1:setColor(G_attributeColor)
        lb2:setColor(G_attributeColor)
        descSize = 20
    elseif vo and vo.appear and vo.appear == 8 then
        backSprie:setOpacity(0)
        tempParam = 0
        local lb1,lb2 = G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2,G_SH-155), {anchorCcp=ccp(0.5,1),type=1,childNum=5,fsize=G_getLS(20,16)})
        lb1:setColor(G_attributeColor)
        lb2:setColor(G_attributeColor)
        descSize = 20
    elseif vo and vo.appear and vo.appear == 9 then
        lbViewHeight = 50
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-18), getlocal("activity_timeLabel").." : "..timeStr, G_getLS(20,16), G_getW(backSprie) - 40, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 5})
    elseif vo and vo.appear and vo.appear >= 10 then
        if vo.appear == 16 then
            backSprie:setOpacity(0)
        end
        lbViewHeight = 45
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        G_addWrapLb(backSprie, ccp(G_getW(backSprie)/2, G_getH(backSprie)-7), getlocal("activity_timeLabel").."\n"..timeStr, G_getLS(20,16), G_getW(backSprie) - 40, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 1})
        if vo.appear >= 15 then
            lbViewHeight = 70
            descSize = G_getLS(20,18)
        end
    else
        local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
        timeTime:setAnchorPoint(ccp(0.5,1))
        timeTime:setColor(G_ColorYellowPro)
        timeTime:setPosition(ccp(titleW*0.5, titleH -10))
        backSprie:addChild(timeTime,3)
        if vo then
            local timeStr=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
            local timeLb=GetTTFLabel(timeStr,24)
            timeLb:setAnchorPoint(ccp(0.5,1))
            timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
            backSprie:addChild(timeLb,3)
            timeLb:setColor(G_ColorYellow)
        end
    end

    -- 描述
    local desStr
    if vo and vo.appear and vo.appear > 1 then
        desStr = getlocal("ac_hdlz_tab1_desc_v"..vo.appear)
    else
        desStr = getlocal("ac_hdlz_tab1_desc")
    end
    local desLabel,descLb = G_LabelTableView(CCSizeMake(titleW-tempParam,lbViewHeight),desStr,descSize,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,0)
    if vo.appear >= 15 then
        desLabel:setTableViewTouchPriority(G_getLS(0,-(self.layerNum-1)*20-5))
    end

    -- i
    local infoBtn = "ac_common_info.png"
    local infoBtnDown = "ac_common_info_down.png"
    local btnIPos = ccp(titleW - 50, titleH - 20)
    if vo.appear and vo.appear == 4 then
        desLabel:setPosition(ccp(10, 15))
    elseif vo.appear and (vo.appear == 7 or vo.appear == 8) then
        desLabel:setPosition(ccp(10, 20))
        descLb:setColor(G_littleBtnColor)
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
    elseif vo.appear and vo.appear == 9 then
        descLb:setColor(ccc3(242, 136, 82))
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
        btnIPos = ccp(G_getW(backSprie)-25, G_getH(backSprie)-35)
    elseif vo.appear and vo.appear == 10 then
        desLabel:setPosition(ccp(10, 2))
        descLb:setColor(G_littleBtnColor)
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
        btnIPos = ccp(G_getW(backSprie)-35, G_getH(backSprie)-30)
    elseif vo.appear and vo.appear == 11 then
        desLabel:setPosition(ccp(10, 2))
        descLb:setColor(G_littleBtnColor)
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
        btnIPos = ccp(G_getW(backSprie)-35, G_getH(backSprie)-30)
    elseif vo.appear and vo.appear == 12 then
        desLabel:setPosition(ccp(10, 2))
        descLb:setColor(G_littleBtnColor)
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
        btnIPos = ccp(G_getW(backSprie)-35, G_getH(backSprie)-30)
    elseif vo.appear and vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
        desLabel:setPosition(ccp(10, 2))
        descLb:setColor(G_littleBtnColor)
        infoBtn = "new_info_btn.png"
        infoBtnDown = "new_info_btn_down.png"
        btnIPos = ccp(G_getW(backSprie)-35, G_getH(backSprie)-30)
        if vo.appear == 15 then
            desLabel:setPosition(ccp(10, -55))
        elseif vo.appear == 16 then
            desLabel:setPosition(ccp(10, 23))
        end
    end

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr
        if vo and vo.appear and vo.appear > 1 then
            tabStr={"\n",getlocal("ac_hdlz_tab1_info3_v"..vo.appear),"\n",getlocal("ac_hdlz_tab1_info2_v"..vo.appear),"\n",getlocal("ac_hdlz_tab1_info1_v"..vo.appear)}
        else
            tabStr={"\n",getlocal("ac_hdlz_tab1_info3"),"\n",getlocal("ac_hdlz_tab1_info2"),"\n",getlocal("ac_hdlz_tab1_info1")}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem(infoBtn,infoBtnDown,infoBtnDown,touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(btnIPos)
    backSprie:addChild(menuDesc,1)

    return backSprie, menuDesc, desLabel
    
end

function acHdlzTab1:showSkinPic(skinId, showType, parent, pos, scaleValue, tagValue)
    local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
    local skinPlist
    if skinCfg then
        local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(showType,skinCfg.shipId, skinId, true)
        if showSkinFlag==true then
            skinPlist = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
        else
            local fleetId = tonumber(RemoveFirstChar(skinCfg.shipId))
            local fid = GetTankOrderByTankId(fleetId)
            local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
            local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
            spriteController:addPlist(plist)
            spriteController:addTexture(png)
            skinPlist = {plist=plist,png=png}
        end

        local function shipTouch(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self.shipIndex = tag
            self:updateAttPanel(self.bannerBg)
        end
        -- 船图标
        local shipBtn = G_addBtn(parent, self.layerNum, pos, "", tankFrameName, tankFrameName, shipTouch, {anchorCcp=ccp(0.5, 0.5), tag=tagValue, touchNum=2, childNum=2})
        shipBtn:setScale(scaleValue)

        -- 选中的光圈
        local selectFrame = G_addSp(parent, pos, "ac_hdlz_shipSelectFrame.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        self.selectBgTb[tagValue] = selectFrame
    end
    return skinPlist
end

function acHdlzTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acHdlzVoApi:getAcVo()
    local bgPic,bgPic2
    if vo.appear and vo.appear > 1 then
        bgPic = "public/acHdlzBkg2_v"..vo.appear..".jpg" -- banner
        bgPic2 = "public/acHdlzBkg_v"..vo.appear..".jpg" -- 背景
        if vo.appear and vo.appear == 8 then
            bgPic = "public/acWyjz/ac_frnd21_hdlz_Banner.jpg" -- banner
        elseif vo.appear >= 10 then
            bgPic = "public/acHdlzBkg2_v"..vo.appear..".png" -- banner
        end
    else
        bgPic = "public/acHdlzBkg2.jpg"
        bgPic2 = "public/acHdlzBkg.jpg"
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create(bgPic)
    local bg2=CCSprite:create(bgPic2)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    bg:setAnchorPoint(ccp(0,1))
    bg:setPosition(20,self.tvH)

    if vo.appear and vo.appear > 1 then
        bg2:setAnchorPoint(ccp(0,0))
        if vo.appear == 3 then
            bg2:setPosition(20,G_is5x(110,60))
        elseif vo.appear == 4 or vo.appear == 5 then
            -- bg2:setPosition(20,G_is5x(250,132))
            bg2:setAnchorPoint(ccp(0,1))
            bg2:setPosition(20,self.tvH-bg:getContentSize().height)
        elseif vo.appear == 6 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 0))
            bg2:setPosition(G_SW/2, 0)
        elseif vo.appear == 7 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, G_SH-80-G_getH(bg)-100)--100
            if G_isIphoneX() == true then
                bg2:setPosition(G_SW/2, G_SH-80-G_getH(bg)-160)
            end
        elseif vo.appear == 8 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH-20)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, G_SH-G_is5x(80,0)-G_getH(bg))--100
            if G_isIphoneX() == true then
                bg2:setPosition(G_SW/2, G_SH-80-G_getH(bg)-60)
            end
            G_addSp(bg, ccp(G_getW(bg),G_getH(bg)/2+G_is5x(28,-12)), "ac_hdlz_boatTitle_v8.png", {anchorCcp=ccp(1,0.5)})
        elseif vo.appear == 9 or vo.appear == 10 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, bg:getPositionY() - G_getH(bg))
        elseif vo.appear == 11 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, bg:getPositionY() - G_getH(bg))
        elseif vo.appear == 12 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, bg:getPositionY() - G_getH(bg))
        elseif vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            bg:setAnchorPoint(ccp(0.5,1))
            bg:setPosition(G_SW/2,self.tvH)

            bg2:setAnchorPoint(ccp(0.5, 1))
            bg2:setPosition(G_SW/2, bg:getPositionY() - G_getH(bg))
        else
            bg2:setPosition(20,G_is5x(150,110))
        end
    else
        bg2:setAnchorPoint(ccp(0,1))
        bg2:setPosition(20,self.tvH-bg:getContentSize().height)
    end
    cell:addChild(bg2, 1)
    cell:addChild(bg, 5)

    if vo.appear ==4 then
        local lightBg = CCSprite:createWithSpriteFrameName("lightBg_v4.png")
        lightBg:setAnchorPoint(ccp(0.5,0.5))
        lightBg:setPosition(ccp(bg:getContentSize().width/2-120,0))
        bg:addChild(lightBg)
    end

    local cfg=vo.acCfg

    -- 战报
    if cfg.report then
        local function logFun(tag,object)
            local report=G_Json.decode(cfg.report)
            local data={data={report=report},isAttacker=true,isReport=true}
            battleScene:initData(data)
        end
        local playItem
        if vo.appear and (vo.appear == 3 or vo.appear == 4 or vo.appear == 5 or vo.appear == 7 or vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13  or vo.appear == 14 ) then
            playItem = GetButtonItem("acwnxp_play.png", "acwnxp_playDown.png", "acwnxp_playDown.png", logFun,k)
        else
            playItem = GetButtonItem("letterBtnPlay.png", "letterBtnPlay_Down.png", "letterBtnPlay_Down.png", logFun,k)
            playItem:setScale(0.6)
        end
        playItem:setAnchorPoint(ccp(0,0))
        local playBtn = CCMenu:createWithItem(playItem)
        playBtn:setPosition(10,10)
        if vo.appear == 4 then
            playBtn:setPosition(3,3)
        end
        playBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        bg:addChild(playBtn)
    end

    -- 涂装展示
    if vo.appear and vo.appear == 3 then
        local skinCfg = boatSkinVoApi:getSkinCfg(cfg.showSkinId)
        if skinCfg then
            local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(2,skinCfg.shipId,cfg.showSkinId,true)
            if showSkinFlag==true then
                self.plist = boatSkinVoApi:loadBattleSkinPlist(skinCfg.shipId)
            else
                local fleetId = tonumber(RemoveFirstChar(skinCfg.shipId))
                local fid = GetTankOrderByTankId(fleetId)
                local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
                local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
                spriteController:addPlist(plist)
                spriteController:addTexture(png)
                self.plist = {plist=plist,png=png}
                -- print("~~~~~~fid: ", fid, plist, png)
            end
            -- print("~~~~~~~~tankFrameName: ", tankFrameName)
            local sprite=CCSprite:createWithSpriteFrameName(tankFrameName)
            sprite:setAnchorPoint(ccp(0.5,0.5))
            sprite:setPosition(100,bg:getContentSize().height*0.5)
            bg:addChild(sprite) --坦克本身
            self.effectPlist = boatSkinVoApi:addSkinEffect(nil,2,sprite,nil,nil,cfg.showSkinId)
        end
    elseif vo.appear == 9 then
        local skinIdTb = cfg.showSkinId
        local posTb = {
            ccp(74, 190),
            ccp(208, 190),
            ccp(128, 66),
            ccp(266, 66),
        }
        for i = 1, #skinIdTb, 1 do
            local skinId = skinIdTb[i]
            self.skinPlist[i] = self:showSkinPic(skinId, 3, bg, posTb[i], 0.4, i)
        end
    end

    local showSkinId
    if #cfg.showSkinId > 0 and vo.appear == 9 then
        showSkinId = cfg.showSkinId[self.shipIndex]
    else
        showSkinId = cfg.showSkinId
    end
    local skinAddAtt=boatSkinVoApi:getSkinAddAtt(showSkinId)
    if (#skinAddAtt)>0  then
        local rightBgHeight = 30
        for k,v in pairs(skinAddAtt) do
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(82,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            rightBgHeight = rightBgHeight + attNameLb:getContentSize().height + 5
        end
        
        -- 涂装名字
        local activeStr,activeLbW
        if vo.appear and vo.appear > 1 then
            activeStr = getlocal("ac_hdlz_lb2_v"..vo.appear)
            activeLbW = 450
        else
            activeStr = getlocal("ac_hdlz_lb2")
            activeLbW = 300
        end

        local activeLb
        if vo.appear == 9 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 20 , G_getH(bg) - 20), activeStr, G_getLS(22,16), 360, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        elseif vo.appear == 10 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 10, G_getH(bg) - 5), activeStr, G_getLS(22,16), 280, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        elseif vo.appear == 11 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 50, G_getH(bg) - 5), activeStr, G_getLS(22,16), 280, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        elseif vo.appear == 12 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 50, G_getH(bg) - 5), activeStr, G_getLS(22,16), 280, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        elseif vo.appear == 13 or vo.appear == 14 or vo.appear == 15 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 50, G_getH(bg) - 5), activeStr, G_getLS(22,16), 280, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        elseif vo.appear == 16 then
            activeLb = G_addWrapLb(bg, ccp(G_getW(bg) - 30, G_getH(bg) - 135), activeStr, G_getLS(22,16), 350, {anchorCcp=ccp(1, 1), lbType="right", childNum = 5})
        else
            activeLb = GetTTFLabelWrap(activeStr,G_getLS(22,16),CCSizeMake(activeLbW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            activeLb:setAnchorPoint(ccp(1,1))
            activeLb:setPosition(bg:getContentSize().width-10,bg:getContentSize().height-10)
            bg:addChild(activeLb,5)
    
            if vo.appear and vo.appear == 3 then
                activeLb:setPositionY(bg:getContentSize().height-30)
            elseif vo.appear == 6 then
                activeLb:setPositionY(bg:getContentSize().height-40)
            elseif vo.appear == 7 then
                activeLb:setPositionY(bg:getContentSize().height-140)
            elseif vo.appear == 8 then
                activeLb:setPositionX(bg:getContentSize().width+60)
                activeLb:setPositionY(bg:getContentSize().height-G_is5x(140,180))
            end
        end

        -- 涂装属性展示
        if vo.appear == 9 then
            self.bannerBg = bg
            self:updateAttPanel(bg)
        else
            local attPosY = activeLb:getPositionY()-activeLb:getContentSize().height-G_is5x(45,25)
            if vo.appear == 15 then
                attPosY = attPosY - 80
            elseif vo.appear == 16 then
                attPosY = attPosY + 20
            end

            for k,v in pairs(skinAddAtt) do
                local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                attNameLb:setAnchorPoint(ccp(1,1))
                attNameLb:setColor(G_subTitleColor)
                bg:addChild(attNameLb, 2)
    
                local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16))
                attValueLb:setAnchorPoint(ccp(0,0.5))
                attValueLb:setColor(G_ColorEquipGreen)
                bg:addChild(attValueLb, 2)
                if vo.appear and (vo.appear == 4 or vo.appear == 6 or vo.appear == 7 or vo.appear == 8) then
                    attNameLb:setColor(G_ColorWhite)
                    attValueLb:setColor(G_ColorYellow)
                elseif vo.appear == 9 then
                    attNameLb:setColor(ccc3(242, 136, 82))
                    attValueLb:setColor(G_ColorWhite)
                elseif vo.appear == 10 then
                    attNameLb:setColor(G_ColorWhite)
                    attValueLb:setColor(ccc3(243, 209, 92))
                elseif vo.appear == 11 then
                    attNameLb:setColor(G_ColorWhite)
                    attValueLb:setColor(ccc3(243, 209, 92))
                elseif vo.appear == 12 then
                    attNameLb:setColor(G_ColorWhite)
                    attValueLb:setColor(ccc3(243, 209, 92))
                elseif vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
                    attNameLb:setColor(G_ColorWhite)
                    attValueLb:setColor(ccc3(243, 209, 92))
                end
    
                attNameLb:setPosition(535,attPosY)
                attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
    
                -- if k==1 or k==3 or k==5 then
                --     attNameLb:setPosition(350,attPosY)
                --     if vo.appear and (vo.appear == 4 or vo.appear == 5 or vo.appear == 6 or vo.appear == 7) then
                --         attNameLb:setPosition(390,attPosY+20)
                --     elseif vo.appear and (vo.appear == 8) then
                --         attNameLb:setPosition(500,attPosY-30)
                --     end
                -- elseif k==2 or k==4 or k==6 then
                --     attNameLb:setPosition(535,attPosY)
                --     if vo.appear and (vo.appear == 4 or vo.appear == 5 or vo.appear == 6 or vo.appear == 7) then
                --         attNameLb:setPosition(550,attPosY+20)
                --     elseif vo.appear and (vo.appear == 8) then
                --         attNameLb:setPosition(620,attPosY-30)
                --     end
                -- end
                -- attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                -- if vo.appear and (vo.appear == 4 or vo.appear == 5 or vo.appear == 6) then
                --     attValueLb:setPosition(attNameLb:getPositionX()-13,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                -- elseif vo.appear and (vo.appear == 8) then
                --     attValueLb:setPosition(attNameLb:getPositionX()-30,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                -- end
                -- if k==2 or k==4 then
                    attPosY = attPosY - attNameLb:getContentSize().height - G_is5x(15,10)
                -- end
            end
        end
    end

    ----------------------------
    local curIdx=vo.p+1
    local curLun=vo.n+1
    local hasJfNum=vo.hdlz_a1
    local jfCfg=cfg.giftList1[curIdx]
    if curLun>cfg.changeNum then
        jfCfg=cfg.giftList2[curIdx]
    end
    local tx=-20
    local ty=-113
    if vo.appear and vo.appear > 1 then
        if vo.appear == 3 then
            ty = ty + 80
        elseif vo.appear == 4 or vo.appear == 5 then
            ty = ty + 100
        elseif vo.appear == 6 then
            if G_isIphone5()==true or G_isIphoneX() == true then
                ty = ty + (1163 - 960)/2 + 150
            else
                ty = ty + 100
            end
        elseif vo.appear == 7 then
            ty = ty + G_is5x(240, 340)
        elseif vo.appear == 8 then
            tx = G_SW/2
            ty = G_SH - G_is5x(570,365)
            if G_isIphoneX() == true then
                ty = ty - 120
            end
        elseif vo.appear == 9 then
            tx = G_getW(bg2)/2
            ty = G_getH(bg2) - G_is5x(230, 160)
        elseif vo.appear == 10 then
            tx = G_getW(bg2)/2
            ty = G_getH(bg2) - G_is5x(230, 190)
        elseif vo.appear == 11 then
            tx = G_getW(bg2)/2
            ty = G_getH(bg2) - G_is5x(230, 190)
        elseif vo.appear == 12 then
            tx = G_getW(bg2)/2
            ty = G_getH(bg2) - G_is5x(230, 190)
        elseif vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            tx = G_getW(bg2)/2
            ty = G_getH(bg2) - G_is5x(230, 190)
        else
            ty = ty + (self.tvH-bg:getContentSize().height-bg2:getPositionY())* 0.5 - 160
        end

        local picName = "ac_hdlz_line.png"
        if vo.appear == 4 then
            picName="ac_hdlz_line_v4.png"
        elseif vo.appear == 6 then
            picName="ac_hdlz_line_v6.png"
        elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            picName="ac_hdlz_line_v8.png"
        end

        local lineSp = CCSprite:createWithSpriteFrameName(picName)
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(320+tx,ty+ 275))
        if vo.appear == 4 then
            lineSp:setPosition(ccp(315+tx,ty+ 265))
        elseif vo.appear == 6 then
            lineSp:setPosition(ccp(355+tx,ty+ 255))
        elseif vo.appear == 7 then
            lineSp:setOpacity(255*0.75)
        elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            lineSp:setPosition(ccp(tx,ty))
        end
        bg2:addChild(lineSp)
    end
    local linePosTb={
                        ccp(95+tx,ty+ 206.5),ccp(115.5+tx,ty+ 293),ccp(190.5+tx,ty+ 288),ccp(261+tx,ty+ 205.5),ccp(375+tx,ty+ 197.5),
                        ccp(470+tx,ty+ 193),ccp(535+tx,ty+ 212),ccp(551+tx,ty+ 314),ccp(494.5+tx,ty+ 354.5),ccp(385+tx,ty+ 376)
                    }
    local btnPosTb={
                        ccp(112+tx,ty+ 161.5),ccp(82+tx,ty+ 254.5),ccp(158+tx,ty+ 324.5),ccp(213+tx,ty+ 247.5),ccp(309+tx,ty+ 176.5),
                        ccp(428+tx,ty+ 218.5),ccp(504+tx,ty+ 166.5),ccp(557+tx,ty+ 269.5),ccp(531+tx,ty+ 346.5),ccp(438+tx,ty+ 364.5),
                        ccp(329.5+tx,ty+ 398)
                    }

    if vo.appear and vo.appear == 6 then
        linePosTb={
            ccp(515.5 + tx, 144.5 + ty),ccp(393.5 + tx, 140 + ty),ccp(285 + tx, 135.5 + ty),ccp(187 + tx, 181.5 + ty),ccp(186 + tx, 336 + ty),
            ccp(286.5 + tx, 402 + ty),ccp(448 + tx, 389 + ty),ccp(483 + tx, 320 + ty),ccp(376.5 + tx, 310 + ty),ccp(323.5 + tx, 293.5 + ty)
        }
        btnPosTb={
            ccp(544 + tx, 196 + ty),ccp(478 + tx, 105 + ty ),ccp(345 + tx, 153 + ty),ccp(205 + tx, 109 + ty),ccp(170 + tx, 264 + ty),
            ccp(190 + tx, 385 + ty),ccp(380 + tx, 415 + ty),ccp(494 + tx, 374 + ty),ccp(458 + tx, 275 + ty),ccp(300 + tx, 353 + ty),
            ccp(332 + tx, 255 + ty)
        }
    elseif vo.appear and vo.appear == 8 or vo.appear == 9 or vo.appear == 10 then
        linePosTb={
            ccp(tx-172, ty+157),ccp(tx-25, ty+133),ccp(tx+140, ty+118),ccp(tx+258, ty+70),ccp(tx+255, ty-83),
            ccp(tx+117, ty-161),ccp(tx-71, ty-163),ccp(tx-218, ty-109),ccp(tx-206, ty),ccp(tx-33, ty-1)
        }
        btnPosTb={
            ccp(tx-172-70, ty+157-50),ccp(tx-172+80, ty+157+10),ccp(tx-25+80, ty+133-30),ccp(tx+140+95, ty+118+20),ccp(tx+258-20, ty+70-80),ccp(tx+255-40, ty-83-60),
            ccp(tx+117-95, ty-161+10),ccp(tx-71-80, ty-163+10),ccp(tx-218-35, ty-109+60),ccp(tx-206+80, ty+10),ccp(tx-33+100, ty-1-60)
        }
    elseif vo.appear == 11 then
        linePosTb={
            ccp(tx-172, ty+157),ccp(tx-25, ty+133),ccp(tx+140, ty+118),ccp(tx+258, ty+70),ccp(tx+255, ty-83),
            ccp(tx+117, ty-161),ccp(tx-91, ty-143),ccp(tx-238, ty-129),ccp(tx-236, ty+20),ccp(tx-43, ty+39)
        }
        btnPosTb={
            ccp(tx-172-70, ty+157-50),ccp(tx-172+80, ty+157+10),ccp(tx-25+80, ty+133-30),ccp(tx+140+95, ty+118+20),ccp(tx+258-20, ty+70-80),ccp(tx+255-40, ty-83-60),
            ccp(tx+117-95, ty-161+10),ccp(tx-56-100, ty-148+10),ccp(tx-228-35, ty-109+60),ccp(tx-201+80, ty+20),ccp(tx-63+100, ty-1-20)
        }
    elseif vo.appear == 12 then
        linePosTb={
            ccp(tx-172, ty+157),ccp(tx-25, ty+133),ccp(tx+140, ty+118),ccp(tx+258, ty+70),ccp(tx+255, ty-83),
            ccp(tx+117, ty-161),ccp(tx-91, ty-143),ccp(tx-238, ty-129),ccp(tx-236, ty+20),ccp(tx-43, ty+39)
        }
        btnPosTb={
            ccp(tx-172-70, ty+157-50),ccp(tx-172+80, ty+157+10),ccp(tx-25+80, ty+133-30),ccp(tx+140+95, ty+118+20),ccp(tx+258-20, ty+70-80),ccp(tx+255-40, ty-83-60),
            ccp(tx+117-95, ty-161+10),ccp(tx-56-100, ty-148+10),ccp(tx-228-35, ty-109+60),ccp(tx-201+80, ty+20),ccp(tx-63+100, ty-1-20)
        }
    elseif vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
        linePosTb={
            ccp(tx-172, ty+157),ccp(tx-25, ty+133),ccp(tx+140, ty+118),ccp(tx+258, ty+70),ccp(tx+255, ty-83),
            ccp(tx+117, ty-161),ccp(tx-91, ty-143),ccp(tx-238, ty-129),ccp(tx-236, ty+20),ccp(tx-43, ty+39)
        }
        btnPosTb={
            ccp(tx-172-70, ty+157-50),ccp(tx-172+80, ty+157+10),ccp(tx-25+80, ty+133-30),ccp(tx+140+95, ty+118+20),ccp(tx+258-20, ty+70-80),ccp(tx+255-40, ty-83-60),
            ccp(tx+117-95, ty-161+10),ccp(tx-56-100, ty-148+10),ccp(tx-228-35, ty-109+60),ccp(tx-201+80, ty+20),ccp(tx-63+100, ty-1-20)
        }
    end               
    local function clkHandler(a,b,tag)
        tag=tag-1
        if tag<1 then
            do return end
        end
        local jfCfg=cfg.giftList1[tag]
        if curLun>cfg.changeNum then
            jfCfg=cfg.giftList2[tag]
        end
        local rewardStr
        if vo.appear and vo.appear > 1 then
            rewardStr = getlocal("ac_hdlz_lb4_v"..vo.appear)
        else
            rewardStr = getlocal("ac_hdlz_lb4")
        end
        G_showReward3(self.layerNum + 1, jfCfg.r, rewardStr)
    end
    for ii=1,10 do

        local linePic = "ac_hdlz_line"
        if vo.appear and vo.appear == 6 then
            linePic = "ac_hdlz_line_v6_"
        elseif vo.appear and vo.appear == 7 then
            linePic = "ac_hdlz_line_v7_"
        elseif vo.appear and (vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 ) then
            linePic = "ac_hdlz_line_v8_"
        end

        local lineSp = CCSprite:createWithSpriteFrameName(linePic..ii..".png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(linePosTb[ii])
        bg2:addChild(lineSp)
        -- lineSp:setOpacity(100)

        local btnStr
        if curIdx+1>ii or ii==1 then
            if vo.appear and vo.appear > 1 then
                btnStr="ac_hdlz_btn2_v2.png"
                if vo.appear == 5 then
                    btnStr = "ac_hdlz_btn2_v5.png"
                elseif vo.appear == 6 then
                    btnStr = "ac_hdlz_btn2_v6.png"
                elseif vo.appear == 7 then
                    btnStr = "ac_hdlz_btn2_v7.png"
                elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16  then
                    btnStr = "ac_hdlz_btn2_v8.png"
                end
            elseif vo.appear == 4 then
                btnStr="ac_hdlz_btn2_v4.png"
            else
                btnStr="ac_hdlz_btn2.png"
            end
        else
            if vo.appear and vo.appear > 1 then
                btnStr="ac_hdlz_btn1_v2.png"
                if vo.appear == 5 then
                    btnStr = "ac_hdlz_btn1_v5.png"
                elseif vo.appear == 6 then
                    btnStr = "ac_hdlz_btn1_v6.png"
                elseif vo.appear == 7 then
                    btnStr = "ac_hdlz_btn1_v7.png"
                elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
                    btnStr = "ac_hdlz_btn1_v8.png"
                end
            elseif vo.appear == 4 then
                btnStr="ac_hdlz_btn1_v4.png"
            else
                btnStr="ac_hdlz_btn1.png"
            end
        end
        local btn = LuaCCSprite:createWithSpriteFrameName(btnStr,clkHandler)
        btn:setAnchorPoint(ccp(0.5,0.5))
        btn:setTag(ii)
        btn:setTouchPriority(-(self.layerNum-1)*20-2)
        btn:setPosition(btnPosTb[ii])
        bg2:addChild(btn)
        -- btn:setOpacity(100)

        if curIdx<=ii then
            lineSp:setVisible(false)
        end
    end
    
    local btnPic
    if vo.appear and vo.appear > 1 then
        btnPic = "ac_hdlz_btn3_v2.png"
        if vo.appear == 5 then
            btnPic = "ac_hdlz_btn3_v5.png"
        elseif vo.appear == 6 then
            btnPic = "ac_hdlz_btn3_v6.png"
        elseif vo.appear == 7 then
            btnPic = "ac_hdlz_btn3_v7.png"
        elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            btnPic = "ac_hdlz_btn3_v8.png"
        end
    elseif vo.appear == 4 then
        btnPic = "ac_hdlz_btn3_v4.png"
    else
        btnPic = "ac_hdlz_btn3.png"
    end

    if vo.appear and (vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16) then
        local btnBg = LuaCCSprite:createWithSpriteFrameName("ac_hdlz_btn3Bg_v8.png",clkHandler)
        btnBg:setAnchorPoint(ccp(0.5,0.5))
        btnBg:setPosition(btnPosTb[11])
        bg2:addChild(btnBg) 
    end

    local btn = LuaCCSprite:createWithSpriteFrameName(btnPic,clkHandler)
    btn:setAnchorPoint(ccp(0.5,0.5))
    btn:setTag(11)
    btn:setTouchPriority(-(self.layerNum-1)*20-2)
    btn:setPosition(btnPosTb[11])
    bg2:addChild(btn)

    
    local boatPic,iconPic
    if vo.appear and vo.appear > 1 then
        boatPic = "ac_hdlz_boat_v"..vo.appear..".png"
        iconPic = "ac_hdlz_item_icon_v"..vo.appear..".png"
        if vo.appear == 6 then
            iconPic = "ac_hdlz_item_icon_v3.png"
        end
    else
        boatPic = "ac_hdlz_boat.png"
        iconPic = "ac_hdlz_item_icon.png"
    end
    local boatSp = LuaCCSprite:createWithSpriteFrameName(boatPic,clkHandler)
    boatSp:setAnchorPoint(ccp(0.5,0.5))
    boatSp:setPosition(btnPosTb[curIdx])
    bg2:addChild(boatSp)

    local jfLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{hasJfNum,jfCfg.scoreNeed}),25)
    jfLb:setAnchorPoint(ccp(0,0.5))
    jfLb:setPosition(G_VisibleSizeWidth*0.5-25,G_is5x(150,110))
    jfLb:setColor(G_subTitleColor)
    cell:addChild(jfLb, 3)

    if vo.appear == 6 then
        jfLb:setPosition(G_VisibleSizeWidth*0.5-25,G_is5x(130,90))
    elseif vo.appear == 7 then
        local paramY = 0
        if G_isIphoneX() == true then
            paramY = 60
        end
        jfLb:setPosition(G_VisibleSizeWidth*0.5-G_is5x(25, -135),G_SH - paramY - G_is5x(1010, 910))
        G_addSp(cell, ccp(G_VisibleSizeWidth*0.5-G_is5x(45, -115),G_SH - paramY - 875 - G_is5x(150, 50)), "ac_hdlz_numBg.png", {childNum=2})
        jfLb:setColor(G_textColor)
    elseif vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
        local paramY = 0
        if G_isIphoneX() == true then
            paramY = 60
        end
        jfLb:setPosition(G_VisibleSizeWidth*0.5-G_is5x(25, -135),G_SH - paramY - G_is5x(1030, 930))
    end

    local boatSp = CCSprite:createWithSpriteFrameName(iconPic)
    boatSp:setAnchorPoint(ccp(1,0.5))
    boatSp:setScale(0.6)
    boatSp:setPosition(jfLb:getPositionX(),jfLb:getPositionY())
    cell:addChild(boatSp, 3)

    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data and sData.data.hdlz then
                acHdlzVoApi:updateData(sData.data.hdlz)
                FormatItem2(sData.data.hdlz.reward,true,true)
                G_dadian2("ac_hdlz_go_"..curIdx,1)
                self:updateUI()
            end
        end
        socketHelper:hdlz_go(realSwitchSubTab)
    end
    local btnStr1 = "BtnCancleSmall.png"
    local btnStr2 = "BtnCancleSmall_Down.png"
    if vo.appear and vo.appear > 1 then
        btnStr1 = "ac_common_btn7.png"
        btnStr2 = "ac_common_btn8.png"
        if vo.appear == 6 then
            btnStr1 = "acZnjy_exchangeBtn.png"
            btnStr2 = "acZnjy_exchangeBtn_down.png"
        elseif vo.appear == 7 or vo.appear == 8 then
            btnStr1 = "BtnOkSmall.png"
            btnStr2 = "BtnOkSmall_Down.png"
        elseif vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16 then
            btnStr1 = "newUI_btn1.png"
            btnStr2 = "newUI_btn1.png"
        end
    end

    local goItem=GetButtonItem(btnStr1,btnStr2,btnStr1,onClick,1," ",25)
    goItem:setAnchorPoint(ccp(0.5,0))
    local goBtn = CCMenu:createWithItem(goItem)
    goBtn:setPosition(G_VisibleSizeWidth*0.5,G_is5x(50,10))
    goBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(goBtn, 3)

    local btnLb = G_addLb(cell, ccp(G_SW*0.5, goBtn:getPositionY() + G_getH(goItem)/2), getlocal("ac_hyhx_lab4"), G_getLS(25, 23), {anchorCcp=ccp(0.5, 0.5), childNum = 11})
    if vo.appear and vo.appear == 6 then
        btnLb:setPositionY(goBtn:getPositionY() + G_getH(goItem)/2 + 10)
        btnLb:setColor(ccc3(112,75,54))
    elseif vo.appear and vo.appear == 7 then
        goBtn:setPosition(G_VisibleSizeWidth*0.5,G_SH - G_is5x(1100, 950))
        if G_isIphoneX() == true then
            goBtn:setPosition(G_VisibleSizeWidth*0.5,G_SH - G_is5x(1160, 950))
        end
        btnLb:setPositionY(goBtn:getPositionY() + G_getH(goItem)/2 )
    elseif vo.appear and (vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear == 13 or vo.appear == 14 or vo.appear == 15 or vo.appear == 16) then
        goBtn:setPosition(G_VisibleSizeWidth*0.5,G_SH - G_is5x(1120, 950))
        if G_isIphoneX() == true then
            goBtn:setPosition(G_VisibleSizeWidth*0.5,G_SH - G_is5x(1180, 950))
        end
        btnLb:setPositionY(goBtn:getPositionY() + G_getH(goItem)/2 )
    end
    if hasJfNum<jfCfg.scoreNeed then
        goItem:setEnabled(false)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acHdlzTab1:updateUI()
    local acVo = acHdlzVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end
function acHdlzTab1:updateAttPanel(parent)
    local vo = acHdlzVoApi:getAcVo()
    local attBg = parent:getChildByTag(100)
    if attBg and tolua.cast(attBg, "LuaCCScale9Sprite") then
        attBg:removeFromParentAndCleanup(true)
        attBg = nil
    end
    attBg = G_addScale9Sp(parent, ccp(G_getW(parent) - 10, 0), "ac_hdlz_attributeBg.png", CCRect(130,170,1,1), CCSizeMake(260, 200), {anchorCcp=ccp(1, 0), childNum=1, tag=100})
    if self.shipIndex ~= nil then
        local showSkinId
        if #vo.acCfg.showSkinId > 0 then
            showSkinId = vo.acCfg.showSkinId[self.shipIndex]
        end
        local skinAddAtt=boatSkinVoApi:getSkinAddAtt(showSkinId)
        if (#skinAddAtt)>0  then
            local attPosY = G_getH(attBg) - 10
            for k,v in pairs(skinAddAtt) do
                local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                attNameLb:setAnchorPoint(ccp(1,1))
                attNameLb:setColor(G_subTitleColor)
                attBg:addChild(attNameLb, 2)
    
                local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16))
                attValueLb:setAnchorPoint(ccp(0,0.5))
                attValueLb:setColor(G_ColorEquipGreen)
                attBg:addChild(attValueLb, 2)
                
                attNameLb:setColor(ccc3(242, 136, 82))
                attValueLb:setColor(G_ColorWhite)
    
                attNameLb:setPosition(130,attPosY)
                attValueLb:setPosition(attNameLb:getPositionX(),attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
    
                attPosY = attPosY - attNameLb:getContentSize().height - G_is5x(15,10)
            end
        end

        for k, v in pairs(self.selectBgTb) do
            if k == self.shipIndex then
                v:setOpacity(255)
            else
                v:setOpacity(0)
            end
        end
    end
end

function acHdlzTab1:dispose()
    if self.plist then
        spriteController:removePlist(self.plist.plist)
        spriteController:removeTexture(self.plist.png)
        self.plist = nil
    end
    if #self.skinPlist > 0 then
        for k, v in pairs(self.skinPlist) do
            if v ~= nil then
                spriteController:removePlist(v.plist)
                spriteController:removeTexture(v.png)
            end
        end
    end
    self.skinPlist = nil
    self.shipIndex = nil
    self.bannerBg = nil
    self.selectBgTb = nil
    
    if self.effectPlist then
      spriteController:removePlist(self.effectPlist.plist)
      spriteController:removeTexture(self.effectPlist.png)
      self.effectPlist = nil
    end
end





