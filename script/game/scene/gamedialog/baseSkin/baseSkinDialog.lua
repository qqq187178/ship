baseSkinDialog={}

function baseSkinDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.skinIndexTb=nil--可现实的皮肤索引列表
    self.useSkinId = nil--当前正在使用的皮肤id
    self.useSkinEndTs = nil -- 当前正在使用的皮肤的结束Cd,tick刷新用

    self.selectedSkin = nil--玩家手动选择的皮肤
    self.selectedDayIndex = nil--配置中天数对应的index
    self.selectedPropId = nil--当配置中有多个道具对应相同时间时所选择的道具
    

    self.attBg = nil

    self.useItem = nil --使用按钮
    self.bottomBg = nil --底部按钮背景，用来刷新

    self.tickUseCdLb = nil
    self.cellTickTb = nil
    self.cellTb = nil
    
    self.proListArr = {}  --道具列表

    return nc
end

function baseSkinDialog:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    -- 页签按钮
    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function baseSkinDialog:initTableView()

    self.useSkinId = baseSkinVoApi:getUseSkinId()
    local picName,skinName,cdStr
    if self.useSkinId and self.useSkinId > 0 then
        local skinCfg = baseSkinVoApi:getSkinCfgById(self.useSkinId)
        if skinCfg then
            picName = skinCfg.pic
            skinName =  baseSkinVoApi:getBaseSkinName(self.useSkinId)
            local statusCd = baseSkinVoApi:getSkinDataById(self.useSkinId)
            if statusCd == 0 then--永久
                cdStr = getlocal("baseSkin_useForever")
            else
                self.useSkinEndTs = statusCd
                cdStr = getlocal("baseSkin_useCd",{GetTimeStr(statusCd - base.serverTime)})
            end
        end
    end
    if picName == nil then
        self.useSkinId = 0--0代表默认的皮肤
        picName = baseSkinVoApi:getDefaultSkinPic()
        skinName = getlocal("player_photo_titleByOld")
        cdStr = getlocal("baseSkin_useForever")
    end
    self.selectedSkin = self.useSkinId--初始选择玩家当前使用的皮肤
    if picName then
        --当前展示的皮肤图标（有预览功能）
        local showSkinImage = CCSprite:createWithSpriteFrameName(picName)
        showSkinImage:setAnchorPoint(ccp(0.5,0))
        if self.useSkinId and (self.useSkinId == 24 or self.useSkinId == 49 or self.useSkinId == 50) then
            showSkinImage:setScale(1.25)
        else
            showSkinImage:setScale(1.5)
        end
        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2,self.parent.mainBgSp:getPositionY() - 460))
        self.bgLayer:addChild(showSkinImage,3)
        showSkinImage:setTag(11)
    end

    if skinName then
        local skinNameLb=GetTTFLabelWrap(skinName,G_getLS(G_t10,25),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        skinNameLb:setAnchorPoint(ccp(0.5,0.5))
        skinNameLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-190))
        self.bgLayer:addChild(skinNameLb,4)
        skinNameLb:setTag(12)
    end

    -- if cdStr then
    --     local useCdLb = GetTTFLabel(cdStr,G_t5)
    --     useCdLb:setAnchorPoint(ccp(0.5,0.5))
    --     self.bgLayer:addChild(useCdLb,5)
    --     useCdLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-230))
    --     useCdLb:setTag(10)
    -- end
    self:updateShowSkin()


    local function onSwitchHandler()
        require "luascript/script/game/scene/gamedialog/championshipWar/chamWarAttDialog"
        local buffDescList = baseSkinVoApi:getTotalBuffDescStr()
        chamWarAttDialog:showAttDialog(self.layerNum+1,buffDescList,getlocal("baseSkin_ownAtt"))
    end
    local attBtn = GetButtonItem("build_skin_ui_icon.png","build_skin_ui_icon.png","build_skin_ui_icon.png", onSwitchHandler)
    local attMenu = CCMenu:createWithItem(attBtn)
    attMenu:setPosition(60, G_VisibleSizeHeight-190)
    attMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(attMenu,6)

    local tb = {touchNum = 4,childNum = 7,paramTb = {}, anchorCcp = ccp(0.5, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum + 2, ccp(G_VisibleSizeWidth-40,attMenu:getPositionY()), 5, "baseSkin_info",tb)

    self.skinIndexTb = baseSkinVoApi:getShowSkinIndexTb()
    self.cellTickTb = {}
    self.cellTb = {}
    local tvY = 120
    local tvH = self.parent.tvTitleBg:getPositionY() -  self.parent.tvTitleBg:getContentSize().height - tvY
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv,9)
    self.tv:setMaxDisToBottomOrTop(120)

    local function changeSkinSuccess()
        self.useSkinId = baseSkinVoApi:getUseSkinId()        
        -- print("~~~~~~~~更改皮肤后刷新显示！！！！",self.useSkinId)
        self.selectedSkin = self.useSkinId
        self.selectedDayIndex = nil
        self.selectedPropId = nil
        self:updateBySelected()
        self:updateShowSkin(true)
        self:updateAtt()
        self:updateUseItem()
        if self.tv then
            self.cellTickTb = {}
            self.cellTb = {}
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    local function clickUse()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectedSkin and self.selectedDayIndex and self.selectedPropId then            
            --前往使用道具
            baseSkinVoApi:changeSkinByUseProp(self.selectedSkin,self.selectedPropId,changeSkinSuccess,self.layerNum+1)
        else
            --前往更换
            baseSkinVoApi:changeSkin(self.selectedSkin,changeSkinSuccess,self.layerNum)
        end
    end
    self.useItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",clickUse,nil,getlocal("armorMatrix_change"),22,111)
    local useBtn=CCMenu:createWithItem(self.useItem)
    useBtn:setPosition(ccp(G_VisibleSizeWidth-100,60))
    useBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(useBtn,10)
    self.useItem:setEnabled(false)
    self:updateBySelected()
    self:updateAtt()
    self:updateUseItem()

    
    
    -- self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight - (tvTitleBg:getPositionY() - tvTitleBg:getContentSize().height)))
    -- self.topforbidSp:setPosition(0,tvTitleBg:getPositionY() - tvTitleBg:getContentSize().height)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function baseSkinDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.skinIndexTb)/4)
   elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth,163)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgSpaceX = (G_SW-20)/4 -- 皮肤背景框所占宽度
        local posX = 10 + bgSpaceX/2
        local cfgIndex
        local maxNum = SizeOfTable(self.skinIndexTb)
 
        local function clickSkinBg(object,fn,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                self.selectedSkin = tag-1
                self.selectedDayIndex = nil
                self.selectedPropId = nil
                self:updateBySelected(true)
                self:updateShowSkin()
                self:updateAtt()
                self:updateUseItem()
            end
        end

        for i=1,4 do
            cfgIndex = idx * 4 + i
            if cfgIndex <= maxNum then
                cfgIndex = self.skinIndexTb[cfgIndex]--cfgIndex-1
                local skinBg = LuaCCSprite:createWithSpriteFrameName("build_skin_ui_cell_bkg1.png",clickSkinBg)
                skinBg:setTouchPriority(-(self.layerNum-1)*20-2)
                skinBg:setTag(1+cfgIndex)
                skinBg:setAnchorPoint(ccp(0.5,0))
                skinBg:setPosition(ccp(posX,0))
                cell:addChild(skinBg)

                local boxBg = CCSprite:createWithSpriteFrameName("build_skin_ui_cell_bkg2.png")
                boxBg:setAnchorPoint(ccp(0.5,0.5))
                boxBg:setPosition(getCenterPoint(skinBg))
                skinBg:addChild(boxBg)
                boxBg:setVisible(false)

                self.cellTb[1+cfgIndex] = boxBg

                

                local skinPic,skinName
                local cdStr
                local tickFlag = false
                local skinScale = 1
                if cfgIndex == 0 then--默认
                    skinPic = baseSkinVoApi:getDefaultSkinPic()
                    skinName = getlocal("player_photo_titleByOld")
                    cdStr = getlocal("foreverTime")
                    skinScale = 0.6
                else
                    local skinCfg = baseSkinVoApi:getSkinCfgById(cfgIndex)
                    if skinCfg then
                        skinPic = skinCfg.icon
                        skinName = baseSkinVoApi:getBaseSkinName(cfgIndex)

                        local statusCd = baseSkinVoApi:getSkinDataById(cfgIndex)
                        if statusCd then
                            if statusCd == 0 then--永久
                                cdStr = getlocal("foreverTime")
                            else
                                cdStr = GetTimeStr(statusCd - base.serverTime)
                                tickFlag = true
                            end
                        end
                    end
                end
                if skinPic then
                    local skinIcon = CCSprite:createWithSpriteFrameName(skinPic)
                    if skinIcon then
                        skinIcon:setScale(skinScale)
                        skinIcon:setPosition(ccp(skinBg:getContentSize().width*0.5, skinBg:getContentSize().height*0.5+10))
                        skinBg:addChild(skinIcon)
                    end
                end
                
                if skinName then
                    local skinNameLb=GetTTFLabelWrap(skinName,G_getLS(18,14),CCSizeMake(skinBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    skinNameLb:setAnchorPoint(ccp(0.5,0.5))
                    skinNameLb:setPosition(ccp(skinBg:getContentSize().width*0.5, 15))
                    skinBg:addChild(skinNameLb)
                    skinNameLb:setTag(2)
                end
                
                if cdStr then
                    local lbBkg = G_addSp(skinBg,ccp(0, G_getH(skinBg)),"build_skin_ui_yq.png",{anchorCcp = ccp(0,1), childNum = 0})
                    
                    if tickFlag == true then--只存储需要tick中刷新的lb,默认的没有cd,所以不用考虑
                        local useCdLb = GetTTFLabel(cdStr,G_t6)
                        useCdLb:setAnchorPoint(ccp(0,0.5))
                        lbBkg:addChild(useCdLb)
                        useCdLb:setPosition(5, G_getH(lbBkg)*0.5)
                        table.insert(self.cellTickTb,{useCdLb,cfgIndex})
                    else
                        G_addSp(lbBkg,ccp(5, G_getH(lbBkg)*0.5),"build_skin_ui_yj.png",{anchorCcp = ccp(0,0.5)})
                    end
                end

                if self.useSkinId == cfgIndex then
                    local sp = CCSprite:createWithSpriteFrameName("build_skin_ui_skin_select.png")
                    sp:setAnchorPoint(ccp(0,0))
                    skinBg:addChild(sp)
                    sp:setPosition(-3,-3)
                end
                if self.selectedSkin == cfgIndex then
                    boxBg:setVisible(true)
                end

                -- 负熵值
                if cfgIndex == 0 then
                else
                    local skinCfg = baseSkinVoApi:getSkinCfgById(cfgIndex)
                    if skinCfg and skinCfg.et then
                        local eIcon = G_addSp(skinBg,ccp(G_getW(skinBg)-40, G_getH(skinBg)-15),"entropy_expIcon.png",{anchorCcp = ccp(0.5,0.5), scale=0.3})
                        G_addLb(skinBg, ccp(G_getW(skinBg)-15, G_getPy(eIcon)), skinCfg.et, 18, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(244, 135, 57)})
                    end
                end
                posX = posX + bgSpaceX
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
   elseif fn=="ccScrollEnable" then
       return 1
   end
end


--用户处理特殊需求,没有可以不写此方法
function baseSkinDialog:doUserHandler()
    self.panelLineBg:setVisible(false)
end

--resetShow 是否重置显示相关的名字和CD（当前显示皮肤发生改变时需要重置）
function baseSkinDialog:updateShowSkin(resetShow)
    if self.selectedSkin then
        local showSkinImage = tolua.cast(self.bgLayer:getChildByTag(11),"CCSprite")
        if showSkinImage then
            local picName,skinCfgId
            if self.selectedSkin == 0 then
                picName = baseSkinVoApi:getDefaultSkinPic()
            else
                picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(self.selectedSkin)
            end
            if picName then
                local sp = tolua.cast(showSkinImage:getChildByTag(1),"CCSprite")
                if sp then
                    sp:removeFromParentAndCleanup(true)
                    sp = nil
                end
                showSkinImage:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName))
                showSkinImage:setOpacity(255)
                
                showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2,self.parent.mainBgSp:getPositionY() - 460))
                -- 先恢复通用缩放，避免从特殊皮肤切回默认后缩放残留
                showSkinImage:setScale(1.5)
                
                if skinCfgId then
                    print("skinCfgId========",skinCfgId)
                    if skinCfgId == 24 or skinCfgId == 49 or skinCfgId == 50 then
                        showSkinImage:setScale(1.25)
                    elseif skinCfgId == 77 then
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-20, self.parent.mainBgSp:getPositionY() - 440))
                    elseif skinCfgId == 85 then
                        showSkinImage:setScale(1.5)
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-20, self.parent.mainBgSp:getPositionY() - 520))
                    elseif skinCfgId == 89 then
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-36, self.parent.mainBgSp:getPositionY() - 460))
                    elseif skinCfgId == 90 then
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-20, self.parent.mainBgSp:getPositionY() - 460))
                    elseif skinCfgId == 95 then
                        showSkinImage:setScale(0.8)
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-20, self.parent.mainBgSp:getPositionY() - 400))
                    elseif skinCfgId == 96 or skinCfgId == 97 or skinCfgId == 98 then
                        showSkinImage:setScale(1.1)
                    elseif skinCfgId == 99 then
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2, self.parent.mainBgSp:getPositionY() - 500))
                    else
                        showSkinImage:setScale(1.5)
                    end
                    G_getMainBuildAddSkin(skinCfgId,showSkinImage,1)
                    if skinCfgId == 35 or skinCfgId == 36 or skinCfgId == 37 or skinCfgId == 39 or skinCfgId == 40 or skinCfgId == 42 or skinCfgId == 45 or skinCfgId == 46 or skinCfgId == 47 or skinCfgId == 48 or skinCfgId == 49 or skinCfgId == 50 or skinCfgId == 51 or skinCfgId == 52 or skinCfgId == 53 or skinCfgId == 55 or skinCfgId == 56 or skinCfgId == 60 or skinCfgId == 61 or skinCfgId == 62 or skinCfgId == 63 or skinCfgId == 64 or skinCfgId >= 66 then
                        showSkinImage:setOpacity(0)
                    end
                end
            end
        end
        -- local useCdLb = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
        local skinNameLb = tolua.cast(self.bgLayer:getChildByTag(12),"CCLabelTTF")
        if skinNameLb then
            if resetShow then
                if self.useSkinId == 0 then
                    self.useSkinEndTs = nil--默认不用刷新Cd
                    skinNameLb:setString(getlocal("player_photo_titleByOld"))
                    -- useCdLb:setString(getlocal("baseSkin_useForever"))
                else
                    local skinCfg = baseSkinVoApi:getSkinCfgById(self.useSkinId)
                    if skinCfg then
                        local statusCd = baseSkinVoApi:getSkinDataById(self.useSkinId)
                        if statusCd > 0 then
                            self.useSkinEndTs = statusCd
                            -- useCdLb:setString(getlocal("baseSkin_useCd",{GetTimeStr(self.useSkinEndTs - base.serverTime)}))
                        else
                            self.useSkinEndTs = nil--永久不用刷新Cd
                            -- useCdLb:setString(getlocal("baseSkin_useForever"))
                        end
                        skinNameLb:setString(baseSkinVoApi:getBaseSkinName(self.useSkinId)) 
                    end
                end
            else
                if self.selectedSkin == 0 then
                    skinNameLb:setString(getlocal("player_photo_titleByOld"))
                else
                    local skinCfg = baseSkinVoApi:getSkinCfgById(self.selectedSkin)
                    skinNameLb:setVisible(true)
                    skinNameLb:setString(baseSkinVoApi:getBaseSkinName(self.selectedSkin)) 
                end
            end
            if self.selectedSkin == self.useSkinId then
                skinNameLb:setVisible(true)
            elseif self.selectedSkin ~= self.useSkinId then
                -- skinNameLb:setVisible(false)
            end
        end
    end
end
--刷新属性显示
function baseSkinDialog:updateAtt()
    local attShow = self.attBg and self.attBg:isVisible() or false
    if self.attBg then
        self.attBg:removeFromParentAndCleanup(true)
        self.attBg = nil
    end

    local attY = G_SH-G_getH(self.parent.mainBgSp)-35
    self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("build_skin_ui_sx_bkg2.png",CCRect(40,40,2,2),function()end)
    self.attBg:setAnchorPoint(ccp(0,0))
    self.attBg:setContentSize(CCSizeMake(G_SW,360))
    self.attBg:setPosition(0,attY)
    self.bgLayer:addChild(self.attBg,5)
    self.attBg:setVisible(attShow)

    local attBg2 = G_addScale9Sp(self.attBg, ccp(0, G_getH(self.attBg)), "build_skin_ui_sx_bkg2.png", CCRect(40,40,2,2), CCSizeMake(G_getW(self.attBg), 0), {anchorCcp=ccp(0,1), childNum=1})
    self.attBg:setOpacity(0)

    local function showSXInfo()
        if self.attBg:isVisible()==true then
            self.attBg:setVisible(false)
            self.sxBtn:setPosition(30, G_getPy(self.parent.tvTitleBg)+36)
            self.sxBtn:setScaleY(1)
        else
            self.attBg:setVisible(true)
            self.sxBtn:setPosition(ccp(30, G_getPy(self.attBg)+G_getH(self.attBg)))
            self.sxBtn:setScaleY(-1)
        end
    end
    if self.sxBtn==nil then
        self.attBg:setVisible(false)
        self.sxBtn =G_addSp(self.bgLayer, ccp(30, G_getPy(self.parent.tvTitleBg)+36), "build_skin_ui_skin_btn.png", {anchorCcp=ccp(0.5,0.5), childNum=12, layerNum=self.layerNum, touchNum=21, callFun=showSXInfo})
    end

    
    local useAtt,useShipType
    local ownAtt,ownShipType,ownAtt2
    local viewFlag = false
    if self.selectedSkin then
        if self.selectedDayIndex then
            local cfgDay = baseSkinVoApi:getSkinDayCfg(self.selectedSkin,self.selectedDayIndex)
            if cfgDay then
                useAtt,useShipType = baseSkinVoApi:getUseAtt(self.selectedSkin,cfgDay)
                ownAtt,ownShipType,ownAtt2 = baseSkinVoApi:getOwnAtt(self.selectedSkin,cfgDay)
            end
            if self.selectedSkin == self.useSkinId then
                local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
                if (cfgDay == 0 and statusCd > 0) or (cfgDay > 0 and statusCd == 0) then
                    viewFlag = true
                end
            else
                viewFlag = true
            end
        else
            local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
            if statusCd then
                useAtt,useShipType = baseSkinVoApi:getUseAtt(self.selectedSkin,statusCd)
                ownAtt,ownShipType,ownAtt2 = baseSkinVoApi:getOwnAtt(self.selectedSkin,statusCd)
            end
        end
    end
    
    local sx = 60
    local lx = 100
    local sy = G_getH(self.attBg)
    local bgW = G_getW(self.attBg) - lx
    local valueSpace = 100--加成属性值所在空间
    local fontSize = G_getLS(20,18)

    if viewFlag == true then
        local lb = G_addLb(self.attBg, ccp(sx, sy-20), getlocal("baseSkin_attView"), fontSize, {anchorCcp=ccp(0,0.5), fColor=ccc3(249,169,98)})
        G_addSp(self.attBg,ccp(sx-5, sy-20),"build_skin_ui_point.png",{anchorCcp = ccp(1,0.5)})
        sy = sy - 30
    end
    
    local nameUseLb = G_addLb(self.attBg, ccp(0,0), getlocal("baseSkin_att_use")..":", fontSize+2, {anchorCcp=ccp(0,0.5), fColor=ccc3(183,241,255)})
    nameUseLb:setPosition(ccp(sx,sy-20))
    sy = sy - 32

    local skinCfg = baseSkinVoApi:getSkinCfgById(self.selectedSkin)
    if skinCfg and skinCfg.cmdCenter then
        local lb = G_addLb(self.attBg, ccp(lx, sy-20), getlocal("baseSkin_changeBuildShow"), fontSize-2, {anchorCcp=ccp(0,0.5), fColor=ccc3(255,227,122)})
        sy = sy - 30
    end

    --使用属性
    if useAtt then
        local showUseAtt = {}
        for k,v in pairs(useAtt) do
            table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
        end
        local len = math.ceil(SizeOfTable(showUseAtt)/2)
        for idx=(len-1),0,-1 do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,2 do
                showIndex = idx * 2 + i
                if showIndex <= SizeOfTable(showUseAtt) then
                    local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                    local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                    if buffStrTb then
                        local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                        local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                        if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                            if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                                useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        else
                            if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                                useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        end
                        useAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = useAttLb:getContentSize().height + 2
                            useAttLb:setPosition(ccp(lx, sy))
                            perTb = {useAttLb,useAttValueLb}
                        else
                            if lineH < useAttLb:getContentSize().height + 2 then
                                lineH = useAttLb:getContentSize().height + 2
                                perTb[1]:setPositionY(sy)
                                perTb[2]:setPositionY(sy)
                            end
                            useAttLb:setPosition(ccp(lx+bgW/2, sy))
                        end
                        self.attBg:addChild(useAttLb,3)
                        useAttLb:setColor(G_textColor2)

                        useAttValueLb:setAnchorPoint(ccp(0,1))
                        useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                        self.attBg:addChild(useAttValueLb,3)
                        useAttValueLb:setColor(G_ownedColor)                        
                    end
                end
            end
            sy = sy - lineH
        end

        if useShipType then
            local shipStr = ""
            for i=1,SizeOfTable(useShipType) do
                local nameStr
                if(useShipType[i]==1)then
                    nameStr=getlocal("tanke")
                elseif(useShipType[i]==2)then
                    nameStr=getlocal("jianjiche")
                elseif(useShipType[i]==3)then
                    nameStr=getlocal("zixinghuopao")
                else
                    nameStr=getlocal("huojianche")
                end
                if shipStr == "" then
                    shipStr = nameStr
                else
                    shipStr = shipStr..","..nameStr
                end
            end

            local lb = G_addWrapLb(self.attBg, ccp(lx,sy), getlocal("baseSkin_effectForShipType",{shipStr}), fontSize, bgw, {anchorCcp=ccp(0,1), fColor=G_weakWarningColor})
            sy = sy - G_getH(lb) - 5
        end
    else
        G_addLb(self.attBg, ccp(lx,sy-20), getlocal("baseSkin_noAtt"), fontSize, {anchorCcp=ccp(0,0.5), fColor=G_textColor2})
        sy = sy - 30
    end


    --拥有属性
    G_addLb(self.attBg, ccp(sx, sy-20), getlocal("baseSkin_att_own")..":", fontSize+2, {anchorCcp=ccp(0,0.5), fColor=ccc3(183,241,255)})
    sy = sy - 35
    if ownAtt or ownAtt2 then
        local showOwnAtt = {}
        if ownAtt then
            for k,v in pairs(ownAtt) do
                table.insert(showOwnAtt,{k,v,1})--1标识受shipType影响
            end
        end
        if ownAtt2 then
            for k,v in pairs(ownAtt2) do
                table.insert(showOwnAtt,{k,v,0})
            end
        end

        local len = math.ceil(SizeOfTable(showOwnAtt)/2)
        for idx=(len-1),0,-1 do
            local showIndex
            local lineH = 0
            local perTb
            for i=1,2 do
                showIndex = idx * 2 + i
                if showIndex <= SizeOfTable(showOwnAtt) then
                    local buffKey,buffValue = showOwnAtt[showIndex][1],showOwnAtt[showIndex][2]
                    local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                    if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                        local ownAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                        local ownAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                        if i == 1 and showIndex == SizeOfTable(showOwnAtt) then
                            if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW then
                                ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        else
                            if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW/2 then
                                ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                            end
                        end
                        ownAttLb:setAnchorPoint(ccp(0,1))
                        if i == 1 then
                            lineH = ownAttLb:getContentSize().height + 2
                            ownAttLb:setPosition(ccp(lx, sy))
                            perTb = {ownAttLb,ownAttValueLb}
                        else
                            if lineH < ownAttLb:getContentSize().height + 2 then
                                lineH = ownAttLb:getContentSize().height + 2
                                perTb[1]:setPositionY(sy)
                                perTb[2]:setPositionY(sy)
                            end
                            ownAttLb:setPosition(ccp(lx + bgW/2, sy))
                        end
                        self.attBg:addChild(ownAttLb,3)
                        ownAttLb:setColor(G_textColor2)

                        ownAttValueLb:setAnchorPoint(ccp(0,1))
                        ownAttValueLb:setPosition(ownAttLb:getPositionX()+ownAttLb:getContentSize().width,ownAttLb:getPositionY())
                        self.attBg:addChild(ownAttValueLb,3)
                        ownAttValueLb:setColor(G_ownedColor)
                    end
                end
            end
            sy = sy - lineH
        end
    else
        G_addLb(self.attBg, ccp(lx,sy-20), getlocal("baseSkin_noAtt"), fontSize, {anchorCcp=ccp(0,0.5), fColor=G_textColor2})
        sy = sy - 30
    end

    local bh = 20
    attBg2:setContentSize(CCSizeMake(G_SW,G_getH(self.attBg)-sy+20))
    self.attBg:setPosition(0,attY - sy + 20)

    if self.attBg:isVisible()==false then
        self.sxBtn:setPosition(30, G_getPy(self.parent.tvTitleBg)+36)
    else
        self.sxBtn:setPosition(ccp(30, G_getPy(self.attBg)+G_getH(self.attBg)))
    end
end

--updateCellBox是否刷新选中框
function baseSkinDialog:updateBySelected(updateCellBox)
    -- if self:checkCanRefresh() == false then
    --     return
    -- end
    if updateCellBox and updateCellBox == true and self.cellTb then
        for k,v in pairs(self.cellTb) do
            local boxBg = tolua.cast(v,"CCSprite")
            if boxBg then
                if self.selectedSkin == (k-1) then
                    boxBg:setVisible(true)
                else
                    boxBg:setVisible(false)
                end
            end
        end
    end
    if self.dayListView then
        self.dayListView:dispose()
        self.dayListView = nil
    end
    if self.propListView then
        self.propListView:dispose()
        self.propListView = nil
    end
    if self.bottomBg then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    if self.proListLayer then
        self.proListLayer:removeFromParentAndCleanup(true)
        self.proListLayer = nil
    end

    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function( ... ) end)
    self.bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-220,120))
    self.bottomBg:setOpacity(0)
    self.bottomBg:setAnchorPoint(ccp(0,0))
    self.bottomBg:setPosition(ccp(20,0))
    self.bgLayer:addChild(self.bottomBg,12)

    self.tickUseCdLb = nil

    if self.selectedSkin then
        if self.selectedSkin == 0 then--默认
            local useCdLb = GetTTFLabel(getlocal("baseSkin_useForever"),G_getLS(G_t5,14))
            useCdLb:setAnchorPoint(ccp(0.5,0.5))
            self.bottomBg:addChild(useCdLb)
            useCdLb:setPosition(ccp(self.bottomBg:getContentSize().width * 0.5, self.bottomBg:getContentSize().height * 0.5))
        else
            local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
            local skinCfg = baseSkinVoApi:getSkinCfgById(self.selectedSkin)
            if skinCfg then
                if statusCd == nil or (statusCd > 0 and (self.selectedSkin == self.useSkinId or base.serverTime > statusCd)) then--未获得
                    self:createPropListLayer()
                else
                    local useCdLb
                    if statusCd == 0 then--永久
                        useCdLb = GetTTFLabel(getlocal("baseSkin_useForever"),G_getLS(G_t5,14))
                    else
                        useCdLb = GetTTFLabel(getlocal("baseSkin_useCd",{GetTimeStr(statusCd - base.serverTime)}),G_getLS(G_t5,14))
                    end
                    useCdLb:setAnchorPoint(ccp(0.5,0.5))
                    self.bottomBg:addChild(useCdLb)
                    useCdLb:setPosition(ccp(self.bottomBg:getContentSize().width * 0.5, self.bottomBg:getContentSize().height * 0.5))

                    self.tickUseCdLb = useCdLb
                end
            end
        end
    end
end

function baseSkinDialog:updateUseItem()
    if self.useItem then
        local itemLb = tolua.cast(self.useItem:getChildByTag(111),"CCLabelTTF")
        local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
        if self.selectedSkin == self.useSkinId then
            if statusCd and statusCd == 0 then
                itemLb:setString(getlocal("armorMatrix_change"))
                self.useItem:setEnabled(false)
            else
                itemLb:setString(getlocal("use"))
                self.useItem:setEnabled(true)
            end
        else
            if statusCd and (statusCd == 0 or base.serverTime <= statusCd) then
                itemLb:setString(getlocal("armorMatrix_change"))
                self.useItem:setEnabled(true)
            else
                itemLb:setString(getlocal("use"))
                self.useItem:setEnabled(true)
            end
        end
    end
end

function baseSkinDialog:tick()
    --刷新当前使用中的皮肤CD
    if self.selectedSkin == self.useSkinId and self.useSkinEndTs then
        if base.serverTime > self.useSkinEndTs then--已过期
            self.useSkinId = 0
            self.selectedSkin = self.useSkinId
            self.selectedDayIndex = nil
            self.selectedPropId = nil
            self:updateBySelected()
            self:updateShowSkin(true)
            self:updateAtt()
            self:updateUseItem()
            if self.tv then
                self.cellTickTb = {}
                self.cellTb = {}
                self.tv:reloadData()
            end

        -- else--未过期，刷新CD
        --     local useCdLb = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
        --     if useCdLb then
        --         useCdLb:setString(getlocal("baseSkin_useCd",{GetTimeStr(self.useSkinEndTs - base.serverTime)}))
        --     end
        end
    end
    
    --刷新玩家获得的皮肤CD
    if self.cellTickTb then
        for k,v in pairs(self.cellTickTb) do
            if v then
                local useCdLb = tolua.cast(v[1],"CCLabelTTF")
                if useCdLb then
                    local statusCd = baseSkinVoApi:getSkinDataById(v[2])
                    if statusCd and statusCd > 0 and base.serverTime <= statusCd then--已过期
                        useCdLb:setString(GetTimeStr(statusCd - base.serverTime))
                    else
                        self.cellTickTb[k] = nil
                        local lbParent = useCdLb:getParent()
                        if lbParent then
                            lbParent:removeFromParentAndCleanup(true)
                            lbParent = nil
                        end
                    end
                end
            end
        end
    end
    
    --刷新玩家当前预览的皮肤CD
    if self.selectedSkin and self.selectedSkin > 0 and self.tickUseCdLb then
        local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
        if statusCd and statusCd > 0 and base.serverTime <= statusCd then
            self.tickUseCdLb:setString(getlocal("baseSkin_useCd",{GetTimeStr(statusCd - base.serverTime)}))
        else
            self.tickUseCdLb = nil
            --cd 时间到 刷新皮肤获取显示
            self:updateBySelected()
            self:updateUseItem()
        end
    end
end

function baseSkinDialog:createPropListLayer()
    local proListData = baseSkinVoApi:getPropList(self.selectedSkin)
    self.proListArr = {}
    self.selectedDayIndex = 1
    self.selectedPropId = proListData[1].propId

    if self.proListLayer then
        self.proListLayer:removeFromParentAndCleanup(true)
        self.proListLayer = nil
    end
    local statusCd = baseSkinVoApi:getSkinDataById(self.selectedSkin)
    local proListLayer = CCLayer:create()
    proListLayer:setAnchorPoint(ccp(0,0))
    proListLayer:setContentSize(CCSizeMake(G_SW,120))
    proListLayer:setPosition(0,0)
    self.proListLayer = proListLayer
    self.bgLayer:addChild(proListLayer,2)

    --获取途径
    local function gotoGetFun(gType,gIndex)
        if gType == "baseSkin" and gIndex then
            if type(gIndex) == "number" then
                if gIndex == 1 then
                    if base.mergedShopSwitch == 1 then
                        local td = allShopVoApi:showAllPropDialog(self.layerNum+1,"gems",4)
                    else
                        local td=shopVoApi:showPropDialog(self.layerNum+1,true,4)
                    end
                end
            else
                if gIndex == "pfzm" then--对应的产出活动名字，后续做活动时添加
                    local pfzmVo = activityVoApi:getActivityVo(gIndex)
                    if pfzmVo ~= nil and activityVoApi:isStart(pfzmVo) == true then
                        --todo 跳转活动
                        G_closeAllCommonDialog()
                        mainUI:showAcAndNote()
                    end
                end
            end
        end
    end

    --未拥有 获取按钮
    local function addCallBack(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local data = proListData[tag]
        self.selectedPropId = data.propId
        self.selectedDayIndex = tag
       
        local getList = baseSkinVoApi:getListByPropId(data.propId)
        local propNum= bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
        local item=FormatItem(data.pro,false)
        smallDialog:showItemGetTypeDialog(item[1],propNum,getList,self.layerNum+1,gotoGetFun)
        self:updateProListArr()
        self:updateAtt()
    end

    --已拥有    显示弹板详情
    local function selectFunc(tag)
        local data = proListData[tag]
        local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
        if propNum <= 0 then
            return false
        end
        self.selectedPropId = data.propId
        self.selectedDayIndex = tag
        self:updateProListArr()
        self:updateAtt()
        return true
    end

    local width = 100
    local offsetX = 75
    for i= 1,#proListData do
        local data = proListData[i]
        local rd = FormatItem(data.pro)
        local proIcon = G_getItemIcon(rd[1],width,true,self.layerNum,selectFunc,nil,nil,nil,i)
        if proIcon then
            proIcon:setTouchPriority(-(self.layerNum-1)*20-20)
            proIcon:setAnchorPoint(ccp(0.5,0.5))
            proIcon:setPosition((i -1) * (width + 20) + offsetX,60)
            self.proListLayer:addChild(proIcon,2)
          
            local pNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
            local proNumLb = G_addLb(proIcon, ccp(width - 4, 0),"x" .. pNum,20, {anchorCcp=ccp(1,0), childNum=1})
            if data.state == -1 then
                local mask = G_addScale9Sp(proIcon, ccp(width*0.5, width*0.5), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(width, width), {opacity = 100,anchorCcp=ccp(0.5,0.5), childNum=1})
                local addBtn,addMenu=G_addBtn(proIcon, self.layerNum, ccp(width*0.5, width*0.5), nil, "build_skin_ui_plus.png", "build_skin_ui_plus.png",addCallBack, {touchNum = 21,tag = i, opacity = 60,anchorCcp=ccp(0.5,0.5),childNum=1, scale=1.2})
                -- addBtn:setOpacity(100)
            end
            local select=G_addSp(proIcon, ccp(width*0.5, width*0.5), "build_skin_ui_cell_select.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1.1})
            select:setVisible(false)
            if pNum <= 0 then
                proNumLb:setColor(ccc3(255,0,0))
            else
                proNumLb:setColor(ccc3(255,255,255))
            end
            self.proListArr[i] = {select = select}

            if statusCd and data.day > 0 and self.selectedDayIndex == 1 then
                self.selectedDayIndex = i
                self.selectedPropId = data.propId
            end
        end
    end
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state == true then
        self.selectedDayIndex = 2
        self:updateAtt()
    end
    self:updateProListArr()
end

function baseSkinDialog:updateProListArr()
    for key, value in pairs(self.proListArr) do
        value.select:setVisible(key == self.selectedDayIndex)
    end
end

function baseSkinDialog:dispose()
    if self.dayListView then
        self.dayListView:dispose()
        self.dayListView = nil
    end
    if self.propListView then
        self.propListView:dispose()
        self.propListView = nil
    end

    self.skinIndexTb = nil
    self.useSkinId = nil--当前正在使用的皮肤id
    self.useSkinEndTs = nil -- 当前正在使用的皮肤的结束Cd,tick刷新用

    self.selectedSkin = nil--玩家手动选择的皮肤
    self.selectedDayIndex = nil--配置中天数对应的index
    self.selectedPropId = nil--当配置中有多个道具对应相同时间时所选择的道具
    
    self.attBg = nil

    self.useItem = nil --使用按钮
    self.bottomBg = nil --底部按钮背景，用来刷新

    self.tickUseCdLb = nil
    self.cellTickTb = nil
    self.cellTb = nil
    self=nil
end
