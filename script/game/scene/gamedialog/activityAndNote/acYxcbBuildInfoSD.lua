
-- 活动 元宵城堡 城堡信息
acYxcbBuildInfoSD=newSmallDialog:new()

function acYxcbBuildInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/newNearSearchImage")
    G_ap("public/acYxcb/acYxcbBuildImage")
    return nc
end

function acYxcbBuildInfoSD:initOtherParams(params)

    if params and params.buildData then
        self.buildData = params.buildData
    end

    if params and params.island then
        self.island = params.island
    end
end

function acYxcbBuildInfoSD:disposeOther()
    base:removeFromNeedRefresh(self)
    G_rp("public/newNearSearchImage")
    G_rp("public/acYxcb/acYxcbBuildImage")
end

function acYxcbBuildInfoSD:initContent()

    G_dayin(self.buildData)

    self.closeBtn:removeFromParentAndCleanup(true)
    self.closeBtn=nil

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg=nil

    local buildPropItem = FormatItem(acYxcbVoApi:getCfg("bulidProp"), nil, true)[1]

    local typeLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-40,self.dialogHeight-33), buildPropItem.name, G_getLS(28,22), 180, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center", isBold=true})
    
    local pic = "acYxcb_build_"..acYxcbVoApi:getVersion()..".png"
    local iconSp = G_addSp(self.bgLayer, ccp(100, self.dialogHeight-70), pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 坐标
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-125,self.dialogHeight-80), getlocal("city_info_coordinate"), G_getLS(20,16), 120, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    G_addLb(self.bgLayer, ccp(G_getPx(typeLb),self.dialogHeight-80), getlocal("city_info_coordinate_style",{self.buildData.x,self.buildData.y}), G_getLS(20,16), {anchorCcp=ccp(1,0.5), childNum=1})

    -- 建造者
    G_addWrapLb(self.bgLayer, ccp(G_getPx(typeLb),self.dialogHeight-110), getlocal("acYxcb_owner",{self.buildData.nickname}), G_getLS(20,16), 240, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    -- 剩余时间
    self.leftTimeLb = G_addWrapLb(self.bgLayer, ccp(G_getPx(typeLb),self.dialogHeight-140), "", G_getLS(20,16), 240, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    local titleBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-210), "nnsImage_rewardbg2.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,2), getlocal("alienMonster_reward"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom", fColor=ccc3(255,216,151)})

    local rewardTb = FormatItem(acYxcbVoApi:getCfg("p1"), nil, true)
    local cellWidth,cellHeight = 90, 100
    local cellNum = SizeOfTable(rewardTb)
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb[idx+1],65,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,85)
            iconSp:setAnchorPoint(ccp(0.5,0))
            iconSp:setPosition(cellWidth/2,10)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            local numLb = GetTTFLabelWrap("x"..FormatNumber(rewardTb[idx+1].num),20,CCSizeMake(85,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(iconSp:getPositionX()+85/2-5,iconSp:getPositionY()-85/2+3)
            cell:addChild(numLb)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(self.dialogWidth-40,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(15,190)
    listTv:setMaxDisToBottomOrTop(20)
    self.bgLayer:addChild(listTv)

    local userList = {}
    if self.buildData and self.buildData.hl then
        userList = self.buildData.hl
    end
    local userNum = #userList

    local showBuildFlag = true

    if userNum > 0 then
        local personNumLb = G_addLb(self.bgLayer, ccp(29,180), getlocal("acYxcb_helpNum",{userNum,acYxcbVoApi:getCfg("helpLimit")}), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=1})

        local cellW = 90
        for k, v in pairs(userList) do
            local params = {}
            params.posX = G_getPx(personNumLb) + (k-1)*cellW
            params.headWidth = 80
            params.posY = G_getPy(personNumLb) - 70 + params.headWidth/2
            params.parent = self.bgLayer
            params.pic = v[3] or 201
            params.border = v[4] or ""
            params.add = v[5] or ""
            G_addPhotoCommon(params)

            if G_checkIsSameNumber(v[1], playerVoApi:getUid()) == true then
                showBuildFlag = false
            end

            G_addWrapLb(self.bgLayer, ccp(params.posX+params.headWidth/2,params.posY-params.headWidth-2), v[2], G_getLS(18,15), params.headWidth, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        end
    else
        G_addLb(self.bgLayer, ccp(self.dialogWidth/2,100), getlocal("acYxcb_noOneBuild"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-40,25), getlocal("acYxcb_buildRwdNum",{acYxcbVoApi:getCfg("rewardLimit")}), G_getLS(20,16), 175, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    if showBuildFlag == true then
        local function clickBtnHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if acYxcbVoApi:checkHasBuildHelpTimes() == false then
                G_showTipsDialog(getlocal("acYxcb_noHelpTimes"))
                do return end
            end

            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(self.island.type, self.island, 4)
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 4)
            sceneGame:addChild(dialog, 4)

            self:close()
        end

        G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 0), nil, "acYxcb_btnBuild.png","acYxcb_btnBuild.png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
    end

    base:addNeedRefresh(self)
end

function acYxcbBuildInfoSD:tick()
    
    if self:checkLayerValid() == false then
        do return end
    end

    if G_isNull(self.leftTimeLb) == false then
        local leftTime = 0
        if self.buildData.zet > base.serverTime then -- 建造中
            leftTime = self.buildData.zet - base.serverTime
        elseif self.buildData.det > base.serverTime then -- 建造完成，消失倒计时
            leftTime = self.buildData.det - base.serverTime
        end
        if leftTime > 0 then
            self.leftTimeLb:setString(getlocal("ac_dybjj_lb8",{GetTimeStrForFleetSlot(leftTime)}))
        else
            self.leftTimeLb:setString(getlocal("acYxcb_buildIsOver"))
        end
    end
end



