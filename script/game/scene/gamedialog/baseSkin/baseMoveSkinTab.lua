baseMoveSkinTab={}

function baseMoveSkinTab:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.wallIndexTb=nil--可现实的皮肤索引列表
    nc.useWallId = nil--当前正在使用的皮肤id
    nc.useWallEndTs = nil -- 当前正在使用的皮肤的结束Cd,tick刷新用

    nc.selectedWall = nil--玩家手动选择的皮肤
    nc.selectedDayIndex = nil--配置中天数对应的index
    nc.selectedPropId = nil--当配置中有多个道具对应相同时间时所选择的道具
    

    nc.attBg = nil

    nc.useItem = nil --使用按钮
    nc.bottomBg = nil --底部按钮背景，用来刷新

    nc.tickUseCdLb = nil
    nc.cellTickTb = nil
    nc.cellTb = nil
    nc.proListArr = {}  --道具列表
    nc.skinPlistTb = {} -- 已加载的plist
   
    return nc
end

function baseMoveSkinTab:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    -- 页签按钮
    self:initTableView()
    return self.bgLayer
end

function baseMoveSkinTab:updateUI()
    self.useSkinId = baseSkinVoApi:getUseSkinId()
    self:updateShowWall(nil,true)
end

--设置对话框里的tableView
function baseMoveSkinTab:initTableView()
    self.useSkinId = baseSkinVoApi:getUseSkinId()
    self.useWallId = baseMoveVoApi:getUseMoveId()
    self.selectedWall = self.useWallId--初始选择玩家当前使用的皮肤
   
    --当前展示的皮肤图标（有预览功能）
    local showWallImage = CCSprite:createWithSpriteFrameName(baseSkinVoApi:getDefaultSkinPic())
    showWallImage:setAnchorPoint(ccp(0.5,0))
    if self.useSkinId and (self.useSkinId == 24 or self.useSkinId == 50) then
        showWallImage:setScale(1)
    else
        showWallImage:setScale(1.2)
    end
    showWallImage:setPosition(ccp(G_VisibleSizeWidth/2,self.parent.mainBgSp:getPositionY() - 460))
    self.bgLayer:addChild(showWallImage,3)
    showWallImage:setTag(11)
    showWallImage:setOpacity(0)
    
    local skinNameLb=GetTTFLabelWrap("",G_getLS(G_t10,25),CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    skinNameLb:setAnchorPoint(ccp(0.5,0.5))
    skinNameLb:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-190))
    self.bgLayer:addChild(skinNameLb,4)
    skinNameLb:setTag(12)

    self:updateShowWall()

    local function onSwitchHandler()
        require "luascript/script/game/scene/gamedialog/championshipWar/chamWarAttDialog"
        local buffDescList = baseMoveVoApi:getTotalBuffDescStr()
        chamWarAttDialog:showAttDialog(self.layerNum+1,buffDescList,getlocal("baseSkin_ownAtt"))
    end
    local attBtn = GetButtonItem("build_skin_ui_icon.png","build_skin_ui_icon.png","build_skin_ui_icon.png", onSwitchHandler)
    local attMenu = CCMenu:createWithItem(attBtn)
    attMenu:setPosition(60, G_VisibleSizeHeight-190)
    attMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(attMenu,6)

    local tb = {touchNum = 4,childNum = 7,paramTb = {}, anchorCcp = ccp(0.5, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum + 2, ccp(G_VisibleSizeWidth-40,attMenu:getPositionY()), 5, "baseMove_info",tb)

    self.wallIndexTb = baseMoveVoApi:getShowWallIndexTb()
    self.wallNum = SizeOfTable(self.wallIndexTb)
    self.cellTickTb = {}
    self.cellTb = {}
    local tvY = 120
    local tvH = self.parent.tvTitleBg:getPositionY() - self.parent.tvTitleBg:getContentSize().height - tvY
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
        self.useWallId = baseMoveVoApi:getUseMoveId()    
        -- print("~~~~~~~~更改皮肤后刷新显示！！！！",self.useWallId)
        self.selectedWall = self.useWallId
        self.selectedDayIndex = nil
        self.selectedPropId = nil
        self:updateBySelected()
        self:updateShowWall(true)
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
        print("~~~~~~~~~~~~~clickUse",self.selectedWall,self.selectedDayIndex,self.selectedPropId)
        if self.selectedWall and self.selectedDayIndex and self.selectedPropId then            
            --前往使用道具
            baseMoveVoApi:changeMoveByUseProp(self.selectedWall,self.selectedPropId,changeSkinSuccess,self.layerNum+1)
        else
            --前往更换
            baseMoveVoApi:requestUseMove(changeSkinSuccess,self.selectedWall)
        end
    end
    self.useItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",clickUse,nil,getlocal("armorMatrix_change"),G_t8,111)
    local useBtn=CCMenu:createWithItem(self.useItem)
    useBtn:setPosition(ccp(G_VisibleSizeWidth-100,60))
    useBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(useBtn,10)
    self.useItem:setEnabled(false)
    self:updateBySelected()
    self:updateAtt()
    self:updateUseItem()

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function baseMoveSkinTab:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return math.ceil(self.wallNum/4)
   elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth,163)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgSpaceX = (G_VisibleSizeWidth-20)/4 -- 皮肤背景框所占宽度
        local posX = 10 + bgSpaceX/2
        local cfgIndex
        local maxNum = self.wallNum
 
        local function clickSkinBg(object,fn,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                self.selectedWall = tag-1
                self.selectedDayIndex = nil
                self.selectedPropId = nil
                self:updateBySelected(true)
                self:updateShowWall()
                self:updateAtt()
                self:updateUseItem()
            end
        end

        for i=1,4 do
            cfgIndex = idx * 4 + i
            if cfgIndex <= maxNum then
                cfgIndex = self.wallIndexTb[cfgIndex]--cfgIndex-1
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

                
                local opi = 255
                local skinPic,skinName
                local cdStr
                local tickFlag = false
                local skinScale = 1
                if cfgIndex == 0 then--默认
                    skinPic = baseSkinVoApi:getDefaultSkinPic()
                    skinName = getlocal("player_photo_titleByOld")
                    cdStr = getlocal("")
                    skinScale = 0.6
                    opi = 0
                else
                    local skinCfg = baseMoveVoApi:getMoveCfgById(cfgIndex)
                    if skinCfg then
                        skinPic = skinCfg.icon
                        skinName = getlocal(skinCfg.name)

                        local statusCd = baseMoveVoApi:getMoveDataById(cfgIndex)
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
                        skinIcon:setPosition(ccp(skinBg:getContentSize().width*0.5, skinBg:getContentSize().height*0.5+23))
                        skinBg:addChild(skinIcon)
                        skinIcon:setOpacity(opi)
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
                        G_addSp(lbBkg,ccp(5, G_getH(lbBkg)*0.5),"build_skin_ui_yj.png",{anchorCcp = ccp(0,0.5), childNum=2})
                    end
                end

                if self.useWallId == cfgIndex then
                    local sp = CCSprite:createWithSpriteFrameName("build_skin_ui_skin_select.png")
                    sp:setAnchorPoint(ccp(0,0))
                    skinBg:addChild(sp)
                    sp:setPosition(-3,-3)
                end
                if self.selectedWall == cfgIndex then
                    boxBg:setVisible(true)
                end

                -- 负熵值
                if cfgIndex == 0 then
                else
                    local skinCfg = baseMoveVoApi:getMoveCfgById(cfgIndex)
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
function baseMoveSkinTab:doUserHandler()
    self.panelLineBg:setVisible(false)
end

--resetShow 是否重置显示相关的名字和CD（当前显示皮肤发生改变时需要重置）
function baseMoveSkinTab:updateShowWall(resetShow,resetSkin)
    if self.selectedWall then
        local showSkinImage = tolua.cast(self.bgLayer:getChildByTag(11),"CCSprite")
        if showSkinImage then
            showSkinImage:stopAllActions()
            local picName,skinCfgId
            self.useSkinId = baseSkinVoApi:getUseSkinId()
            if self.useSkinId == 0 then
                picName = baseSkinVoApi:getDefaultSkinPic()
            else
                picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(self.useSkinId)
            end
            if picName and resetSkin then
                local sp = tolua.cast(showSkinImage:getChildByTag(1),"CCSprite")
                if sp then
                    sp:removeFromParentAndCleanup(true)
                    sp = nil
                end
                showSkinImage:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName))
                showSkinImage:setOpacity(255)
                if self.useSkinId == 0 then
                    showSkinImage:setAnchorPoint(ccp(0.5,0.15))
                end
                if skinCfgId then
                    if skinCfgId == 24 or skinCfgId == 50 then
                        showSkinImage:setScale(1.1)
                    elseif skinCfgId == 77 then
                        showSkinImage:setScale(1.2)
                    elseif skinCfgId == 90 then
                        showSkinImage:setScale(1.2)
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2-10,self.parent.mainBgSp:getPositionY() - 460))
                    elseif skinCfgId == 93 then
                        showSkinImage:setScale(1.5)
                    elseif skinCfgId == 97 then
                        -- 仅对97做界面展示微调：沿用原有逻辑，只改外层大小和位置
                        showSkinImage:setScale(0.9)
                        showSkinImage:setPosition(ccp(G_VisibleSizeWidth/2,self.parent.mainBgSp:getPositionY() - 460))
                    elseif skinCfgId == 95 then
                        showSkinImage:setScale(0.75)
                    elseif skinCfgId == 96 or skinCfgId == 98 or skinCfgId == 99 then
                        showSkinImage:setScale(0.9)
                    elseif skinCfgId == 102 then
                        showSkinImage:setScale(0.8)
                    else
                        showSkinImage:setScale(1.2)
                    end
                   G_getMainBuildAddSkin(skinCfgId,showSkinImage,1)


                    if skinCfgId >= 101 or skinCfgId == 99 or skinCfgId == 98 or skinCfgId == 86 or skinCfgId == 35 or skinCfgId == 36 or skinCfgId == 37 or skinCfgId == 39 or skinCfgId == 40 or skinCfgId == 42 or skinCfgId == 45 or skinCfgId == 46 or skinCfgId == 47 or skinCfgId == 48 or skinCfgId == 50 or skinCfgId == 51 or skinCfgId == 52 or skinCfgId == 53 or skinCfgId == 54 or skinCfgId == 56 or skinCfgId == 74 or skinCfgId == 77 or skinCfgId == 80 or skinCfgId == 90 or skinCfgId == 93 or skinCfgId == 94 then
                        showSkinImage:setOpacity(0)
                    end
                end
            end

            if G_isNull(showSkinImage:getParent()) == false then
                for i=1,6 do
                    local sp = tolua.cast(showSkinImage:getParent():getChildByTag(17000+i),"CCSprite")
                    if sp then
                        sp:removeFromParentAndCleanup(true)
                        sp = nil
                    end
                end
            end

            local pic,moveCfgId = baseMoveVoApi:getMovePicByCfgId(self.selectedWall)
            if moveCfgId then
                --当前展示的皮肤图标（有预览功能）
                local sp, plistTb = baseMoveVoApi:getMoveSpByCfgId(moveCfgId,showSkinImage)
                if plistTb then
                    for k,v in pairs(plistTb) do
                        table.insert(self.skinPlistTb, v)
                    end
                end
            end
        end
        -- local useCdLb = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
        local skinNameLb = tolua.cast(self.bgLayer:getChildByTag(12),"CCLabelTTF")
        if skinNameLb then
            if resetShow then
                if self.useWallId == 0 then
                    self.useWallEndTs = nil--默认不用刷新Cd
                    skinNameLb:setString("")
                    -- useCdLb:setString("")
                else
                    local skinCfg = baseMoveVoApi:getMoveCfgById(self.useWallId)
                    if skinCfg then
                        local statusCd = baseMoveVoApi:getMoveDataById(self.useWallId)
                        if statusCd > 0 then
                            self.useWallEndTs = statusCd
                        else
                            self.useWallEndTs = nil--永久不用刷新Cd
                        end
                        skinNameLb:setString(getlocal(skinCfg.name)) 
                    end
                end
            else
                if self.selectedWall == 0 then
                    skinNameLb:setString(getlocal("player_photo_titleByOld"))
                else
                    local skinCfg = baseMoveVoApi:getMoveCfgById(self.selectedWall)
                    skinNameLb:setVisible(true)
                    skinNameLb:setString(getlocal(skinCfg.name)) 
                end
            end
            if self.selectedWall == self.useWallId then
                skinNameLb:setVisible(true)
            end
        end
    end
end
--刷新属性显示
function baseMoveSkinTab:updateAtt()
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

    
    local useAtt,useShipType,useAtt2
    local ownAtt,ownShipType,ownAtt2
    local viewFlag = false
    if self.selectedWall then
        if self.selectedDayIndex then
            local cfgDay = baseMoveVoApi:getMoveDayCfg(self.selectedWall,self.selectedDayIndex)
            if cfgDay then
                useAtt,useShipType,useAtt2 =  baseMoveVoApi:getUseAtt(self.selectedWall,cfgDay)
                ownAtt,ownShipType,ownAtt2 = baseMoveVoApi:getOwnAtt(self.selectedWall,cfgDay)
            end
            if self.selectedWall == self.useWallId then
                local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
                if (cfgDay == 0 and statusCd > 0) or (cfgDay > 0 and statusCd == 0) then
                    viewFlag = true
                end
            else
                viewFlag = true
            end
        else
            local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
            if statusCd then
                useAtt,useShipType,useAtt2 = baseMoveVoApi:getUseAtt(self.selectedWall,statusCd)
                ownAtt,ownShipType,ownAtt2 = baseMoveVoApi:getOwnAtt(self.selectedWall,statusCd)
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

    local skinCfg = baseMoveVoApi:getMoveCfgById(self.selectedWall)
    if skinCfg and skinCfg.cmdCenter then
        local lb = G_addLb(self.attBg, ccp(lx, sy-20), getlocal("baseSkin_changeBuildShow"), fontSize-2, {anchorCcp=ccp(0,0.5), fColor=ccc3(255,227,122)})
        sy = sy - 30
    end

    --使用属性
    if useAtt or useAtt2 then
        local showUseAtt = {}
        if useAtt then
            for k,v in pairs(useAtt) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
        end
        if useAtt2 then
            for k,v in pairs(useAtt2) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
        end
        local len = math.ceil(SizeOfTable(showUseAtt)/2)
        for idx=(len-1),0,-1 do
            local showIndex
            local lineH = 0
            local perTb = {}
            for i=1,2 do
                showIndex = idx * 2 + i
                if showIndex <= SizeOfTable(showUseAtt) then
                    local buffMapKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                    local buffStrTb = baseMoveVoApi:getEnemyBuffDesc(buffMapKey, buffValue)
                    if buffStrTb then
                        local useAttValueLb=GetTTFLabel("-"..buffStrTb[2],fontSize)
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
                                if perTb[1] then
                                    perTb[1]:setPositionY(sy)
                                end
                                if perTb[2] then
                                    perTb[2]:setPositionY(sy)
                                end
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
function baseMoveSkinTab:updateBySelected(updateCellBox)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== false then
        return
    end
    if updateCellBox and updateCellBox == true and self.cellTb then
        for k,v in pairs(self.cellTb) do
            local boxBg = tolua.cast(v,"CCSprite")
            if boxBg then
                if self.selectedWall == (k-1) then
                    boxBg:setVisible(true)
                else
                    boxBg:setVisible(false)
                end
            end
        end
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

    if self.selectedWall then
        if self.selectedWall == 0 then--默认
            local useCdLb = GetTTFLabel(getlocal("baseSkin_useForever"),G_getLS(G_t5,14))
            useCdLb:setAnchorPoint(ccp(0.5,0.5))
            self.bottomBg:addChild(useCdLb)
            useCdLb:setPosition(ccp(self.bottomBg:getContentSize().width * 0.5, self.bottomBg:getContentSize().height * 0.5))
        else
            local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
            local skinCfg = baseMoveVoApi:getMoveCfgById(self.selectedWall)
            if skinCfg then
                if statusCd == nil or (statusCd > 0 and (self.selectedWall == self.useWallId or base.serverTime > statusCd)) then--未获得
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

function baseMoveSkinTab:updateUseItem()
    if self.useItem then
        local itemLb = tolua.cast(self.useItem:getChildByTag(111),"CCLabelTTF")
        local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
        if self.selectedWall == self.useWallId then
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

function baseMoveSkinTab:createPropListLayer()
    local proListData = baseMoveVoApi:getPropList(self.selectedWall)
    self.proListArr = {}
    self.selectedDayIndex = 1
    self.selectedPropId = proListData[1].propId

    if self.proListLayer then
        self.proListLayer:removeFromParentAndCleanup(true)
        self.proListLayer = nil
    end
    
    local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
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
        elseif gType == "armyUniform" then
            G_closeAllCommonDialog()
            G_closeAllSmallDialog()
            playerVoApi:showPlayerDialog(4,3)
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
        proIcon:setTouchPriority(-(self.layerNum-1)*20-20)
        if proIcon then
            proIcon:setAnchorPoint(ccp(0.5,0.5))
            proIcon:setPosition((i -1) * (width + 20) + offsetX,60)
            self.proListLayer:addChild(proIcon,2)
          
            local pNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(data.propId))) or 0
            local proNumLb = G_addLb(proIcon, ccp(width - 4, 0),"x" .. pNum,20, {anchorCcp=ccp(1,0), childNum=1})
            if data.state == -1 then
                local mask = G_addScale9Sp(proIcon, ccp(width*0.5, width*0.5), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(width, width), {opacity = 100,anchorCcp=ccp(0.5,0.5), childNum=1})
                local addBtn,addMenu=G_addBtn(proIcon, self.layerNum, ccp(width*0.5, width*0.5), nil, "build_skin_ui_plus.png", "build_skin_ui_plus.png",addCallBack, {touchNum = 21,tag = i, opacity = 60,anchorCcp=ccp(0.5,0.5),childNum=1, scale=1.2})
                addBtn:setOpacity(100)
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
    self:updateProListArr()

end

function baseMoveSkinTab:updateProListArr()
    for key, value in pairs(self.proListArr) do
        value.select:setVisible(key == self.selectedDayIndex)
    end
end

function baseMoveSkinTab:tick()
    --刷新当前使用中的皮肤CD
    if self.selectedWall == self.useWallId and self.useWallEndTs then
        if base.serverTime > self.useWallEndTs then--已过期
            self.useWallId = 0
            self.selectedWall = self.useWallId
            self.selectedDayIndex = nil
            self.selectedPropId = nil
            self:updateBySelected()
            self:updateShowWall(true)
            self:updateAtt()
            self:updateUseItem()
            if self.tv then
                self.cellTickTb = {}
                self.cellTb = {}
                self.tv:reloadData()
            end
        end
    end
    
    --刷新玩家获得的皮肤CD
    if self.cellTickTb then
        for k,v in pairs(self.cellTickTb) do
            if v then
                local useCdLb = tolua.cast(v[1],"CCLabelTTF")
                if useCdLb then
                    local statusCd = baseMoveVoApi:getMoveDataById(v[2])
                    if statusCd and statusCd > 0 and base.serverTime <= statusCd then--已过期
                        useCdLb:setString(GetTimeStr(statusCd - base.serverTime))
                    else
                        self.cellTickTb[k] = nil
                        useCdLb:removeFromParentAndCleanup(true)
                        useCdLb = nil
                    end
                end
            end
        end
    end
    
    --刷新玩家当前预览的皮肤CD
    if self.selectedWall and self.selectedWall > 0 and self.tickUseCdLb then
        local statusCd = baseMoveVoApi:getMoveDataById(self.selectedWall)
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

function baseMoveSkinTab:dispose()
    if self.dayListView then
        self.dayListView:dispose()
        self.dayListView = nil
    end
    if self.propListView then
        self.propListView:dispose()
        self.propListView = nil
    end

    if self.skinPlistTb then
        for k, v in pairs(self.skinPlistTb) do
            G_rp(v)
        end
    end

    self.wallIndexTb = nil
    self.useWallId = nil--当前正在使用的皮肤id
    self.useWallEndTs = nil -- 当前正在使用的皮肤的结束Cd,tick刷新用

    self.selectedWall = nil--玩家手动选择的皮肤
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
