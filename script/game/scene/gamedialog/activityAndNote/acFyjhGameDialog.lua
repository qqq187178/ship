-- 活动 飞鹰计划 游戏界面
acFyjhGameDialog=commonDialog:new()

function acFyjhGameDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.autoStartTime = nil
    nc.costNum = 0
    nc.cellStatusTb = {}
    nc.goldSpTb = {}
    nc.openFlag = nil -- 是否正在播放挖掘动画
    nc.chapterId = nil -- 当前关卡id
    nc.mapId = nil -- 当前地图id

    nc.specialSpTag = 10000
    nc.goldSpTag = 20000
    nc.targetScale = nil

    G_ap("public/acFyjh/acFyjhEffImage1")
    G_ap("public/acFyjh/acFyjhEffImage2")
    return nc
end

function acFyjhGameDialog:initTableView()
    self:initContent()
    
    -- 每次进入地图，先检查是否有卡收集物，如果有，请求后端修复数据
    self:testGoldHandler()
end

function acFyjhGameDialog:initContent()

    self.chapterId = acFyjhVoApi:getCurChapterId()
    self.mapId = acFyjhVoApi:getCurMapId()

    G_addSp_noPlist(self.bgLayer, "public/acFyjh/acFyjh_bkg2.jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})

    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-105), getlocal("ac_fyjh_gameTitle"), G_getLS(26,20), 190, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newGoldColor})

    self.scoreLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-148), getlocal("serverwar_get_point")..acFyjhVoApi:getCurMapScore(), G_getLS(22,18), 260, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})
    
    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.openFlag == true then
            do return end
        end
        if tag == 11 then
            acFyjhVoApi:showRwdDisplaySD(self.layerNum+1,self)
        elseif tag == 12 then -- 自动挖掘
            if acFyjhVoApi:checkCurMapIsPass() == true then
                do return end
            end
            local costItem = acFyjhVoApi:getCostItem()
            if acFyjhVoApi:getPropNum(costItem.key) < 1 then
                G_showTipsDialog(getlocal("noenough_prop1"))
                do return end
            end
            local function confirm()
                self.autoStartTime = G_getCurDeviceMillTime()
                self:autoOpenHandler()
            end
            if acFyjhVoApi:checkShowAutoTips() == true then
                G_showSureAndCancle2(self.layerNum+1,getlocal("ac_fyjh_prompt1"),confirm)
                G_setCache("acFyjhAutoTips", base.serverTime)
            else
                confirm()
            end
        elseif tag == 13 then -- 铲子的来源途径
            require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
            acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "fyjh", acFyjhVoApi:getCfg("getActive"))
        end
    end

    local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=8})
    btnItem1:setPosition(G_SW-42, G_SH-465)

    local btnItem2 = GetButtonItem6("acFyjh_autoBtn.png",clickBtnHandler)
    btnMenu:addChild(btnItem2)
    btnItem2:setTag(12)
    btnItem2:setAnchorPoint(ccp(0.5,0.5))
    btnItem2:setPosition(43, G_SH-465)

    G_addWrapLb(btnItem2, ccp(G_getW(btnItem2)/2,13), getlocal("ac_fyjh_autoBtn"), G_getLS(20,16), G_getW(btnItem2)-5, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})

    local numBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-455), "BlackBg.png",CCRect(4, 4, 2, 2), CCSizeMake(120, 25), {anchorCcp=ccp(0.5,0.5), childNum=1})
    numBgSp:setOpacity(130)

    local costItem = acFyjhVoApi:getCostItem()

    local itemSp = G_addItem(numBgSp, self.layerNum, ccp(0,G_getH(numBgSp)/2), 40, costItem, {anchorCcp=ccp(0.5,0.5),touchNum=5,childNum=1,isHideInfoPanelNum=true,isNoBg=true})

    local ownNum = FormatNumber(acFyjhVoApi:getPropNum(costItem.key))
    self.costNumLb = G_addLb(numBgSp, ccp(G_getW(numBgSp)/2,G_getH(numBgSp)/2), ownNum, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorWhite})

    local btnItem3 = GetButtonItem6("newUI_plusBtn.png",clickBtnHandler)
    btnMenu:addChild(btnItem3)
    btnItem3:setTag(13)
    btnItem3:setAnchorPoint(ccp(0,0.5))
    btnItem3:setPosition(G_getPx(numBgSp)+G_getW(numBgSp)/2+2, G_getPy(numBgSp))

    -- 本地测试专用
    if G_curPlatName() == "0" then
        
        local function testHander()
            if self.openFlag == true then
                do return end
            end
            local function selectNumCallBack(selectNum)
                local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.fyjh then
                        acFyjhVoApi:updateData(sData.data.fyjh)
                        local layerNum = self.layerNum
                        self:close()
                        acFyjhVoApi:showGameDialog(layerNum)
                    end
                end
                socketHelper:acFyjh_test(requestCallBack,selectNum)
            end
            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum
            params.titleStr = " "
            params.width = 540
            params.height = 350
            params.jpgBg = true

            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = selectNumCallBack
            params.dataTb.item = nil
            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("confirm")}
            params.dataTb.selectMax = SizeOfTable(acFyjhVoApi:getCfg("randList"))
            params.dataTb.selectMin = 1
            params.dataTb.costItem = nil
            
            G_showSelectNumNewSD(params)
        end
        local btnItem4 = GetButtonItem6("newUI_btn5.png",testHander,getlocal("play_raid_checkPoint"),20)
        btnMenu:addChild(btnItem4)
        btnItem4:setAnchorPoint(ccp(0.5,0.5))
        btnItem4:setPosition(80, 100)

        local function testHander2()
            if self.openFlag == true then
                do return end
            end
            self:testGoldHandler()
        end
        local btnItem5 = GetButtonItem6("newUI_btn5.png",testHander2,getlocal("检查收集物"),20)
        btnMenu:addChild(btnItem5)
        btnItem5:setAnchorPoint(ccp(0.5,0.5))
        btnItem5:setPosition(400, 100)

        local function testHander3()
            if self.openFlag == true then
                do return end
            end
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.fyjh then
                    acFyjhVoApi:updateData(sData.data.fyjh)
                    local layerNum = self.layerNum
                    self:close()
                    acFyjhVoApi:showGameDialog(layerNum)
                end
            end
            socketHelper:acFyjh_test(requestCallBack)
        end
        local btnItem6 = GetButtonItem6("newUI_btn5.png",testHander3,getlocal("重置关卡"),20)
        btnMenu:addChild(btnItem6)
        btnItem6:setAnchorPoint(ccp(0.5,0.5))
        btnItem6:setPosition(240, 100)

        local function testHander4()
            if self.openFlag == true then
                do return end
            end
            acFyjhVoApi:switchTestMode()
            local layerNum = self.layerNum
            self:close()
            acFyjhVoApi:showGameDialog(layerNum)
        end
        local btnItem7 = GetButtonItem6("newUI_btn5.png",testHander4,getlocal("测试模式切换"),20)
        btnMenu:addChild(btnItem7)
        btnItem7:setAnchorPoint(ccp(0.5,0.5))
        btnItem7:setPosition(560, 100)
    end

    self:initTarget()
    self:initMap()
end

function acFyjhGameDialog:refreshCostNumLb()
    if G_isNull(self.costNumLb) == false then
        local costItem = acFyjhVoApi:getCostItem()
        local ownNum = FormatNumber(acFyjhVoApi:getPropNum(costItem.key))
        self.costNumLb:setString(ownNum)
    end
end

function acFyjhGameDialog:refreshScoreLb()
    if G_isNull(self.scoreLb) == false then
        self.scoreLb:setString(getlocal("serverwar_get_point")..acFyjhVoApi:getCurMapScore())
    end
end

function acFyjhGameDialog:initTarget()
    if G_isNull(self.targetLayer) == false then
        self.targetLayer:removeFromParentAndCleanup(true)
        self.targetLayer = nil
    end

    self.targetLayer = CCLayer:create()
    self.targetLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.targetLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.targetLayer, 1)

    local gIdList = acFyjhVoApi:getGidList()
    if gIdList then
        local num = #gIdList
        local posXTb = G_getIconSequencePosx(2,600/num,G_SW/2,num)
        for k, v in pairs(gIdList) do
            local gCfg = acFyjhVoApi:getGoldCfg(v)
            if gCfg then
                local gSp = G_addSp(self.targetLayer, ccp(posXTb[k]+5, G_SH-260-5), "acFyjh_pic_"..gCfg.pic..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=1000+v, scale=self:getTargetScale()})
                if acFyjhVoApi:checkGoldIsGet(v) == false then
                    gSp:setColor(G_ColorBlack)
                end
            end
        end
    end
end

function acFyjhGameDialog:getTargetScale()
    if self.targetScale == nil then
        local gIdList = acFyjhVoApi:getGidList()
        if gIdList then
            -- 所有目标宝贝的总宽度
            local goldWidth = 0
            -- 所有宝贝的最高高度
            local goldHeightMax = 0
            for k, v in pairs(gIdList) do
                local gCfg = acFyjhVoApi:getGoldCfg(v)
                if gCfg then
                    local sp = CCSprite:createWithSpriteFrameName("acFyjh_pic_"..gCfg.pic..".png")
                    goldWidth = goldWidth + G_getW(sp)
                    goldHeightMax = math.max(G_getH(sp), goldHeightMax)
                end
            end
            local widthScale, heightScale = 1, 1
            if goldWidth > 600 then
                widthScale = 600 / goldWidth
            end
            if goldHeightMax > 180 then
                heightScale = 180 / goldHeightMax
            end
            self.targetScale = math.min(widthScale, heightScale)
        end
    end
    return self.targetScale or 1
end

function acFyjhGameDialog:getCellPos(x,y)
    local sx, sy = G_SW/2-490/2+5, G_SH-490
    local cellWidth = 60
    return sx+30+(x-1)*cellWidth, sy-30-(y-1)*cellWidth
end

-- 重置所有格子状态
function acFyjhGameDialog:resetCellStatus()
    self.cellStatusTb = {}
end

-- 设置格子状态
function acFyjhGameDialog:setCellStatus(x,y,status)
    self.cellStatusTb[tostring(y*100+x)] = status
end

-- 获取格子状态
function acFyjhGameDialog:getCellStatus(x,y)
    return self.cellStatusTb[tostring(y*100+x)] or -1
end

function acFyjhGameDialog:initMap()

    if G_isNull(self.mapLayer) == false then
        self.mapLayer:removeFromParentAndCleanup(true)
        self.mapLayer = nil
    end

    self.mapLayer = CCLayer:create()
    self.mapLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.mapLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.mapLayer, 1)

    local function clickCellHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.openFlag == true then
            do return end
        end
        if acFyjhVoApi:checkCurMapIsPass() == true then
            do return end
        end
        if acFyjhVoApi:checkIsDisplayStatus() == true then
            G_showTipsDialog(getlocal("activity_kuangnuzhishi_endToReward"))
            do return end
        end
        local costItem = acFyjhVoApi:getCostItem()
        if acFyjhVoApi:getPropNum(costItem.key) < 1 then
            G_showTipsDialog(getlocal("noenough_prop1"))
            do return end
        end
        local x = tag % 100
        local y = math.floor(tag / 100)
        local status = acFyjhVoApi:getMapCellStatus(x,y)
        -- print("x,y status=== ",x,y,status)
        if status > 0 then
            local function cb()
            end
            self:openHandler(x,y,cb)
        end
    end

    self:resetCellStatus()
    -- 铺格子
    local rowNum = acFyjhVoApi:getRowNum()
    for y = 1, rowNum, 1 do
        for x = 1, rowNum, 1 do
            local status = acFyjhVoApi:getMapCellStatus(x,y)
            local pic = "newUI_closeBtn3.png"
            if status >= 0 then
                pic = "acFyjh_mapCell"..status..".png"
            end
            local posX, posY = self:getCellPos(x,y)
            local childNum = status == 0 and 0 or 5
            local cellSp = G_addSp(self.mapLayer, ccp(posX, posY), pic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=childNum, tag=y*100+x})
            if status > 0 then
                local touchSp = G_addSp(cellSp, getCenterPoint(cellSp), pic, {anchorCcp=ccp(0.5, 0.5), childNum=1, callFun=clickCellHandler, tag=y*100+x, layerNum=self.layerNum, touchNum=5})
                touchSp:setVisible(false)
            end
            self:setCellStatus(x,y,status)
            if status == -1 and acFyjhVoApi:checkTestMode() == false then
                cellSp:setVisible(false)
            end

            -- 获取地图真实值，判断是否有宝贝
            local value = acFyjhVoApi:getMapCellValue(x,y)
            if acFyjhVoApi:checkTestMode() == true and value > 0 then
                G_addLb(self.mapLayer, ccp(posX, posY), value, 26, {anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center", fColor=G_ColorRed, isBold=true})
            end

            local propChildNum = acFyjhVoApi:checkTestMode() == true and 6 or 1
            -- 有宝贝
            if acFyjhVoApi:checkValueIsGold(value) == true then
                -- 判断是不是锚点
                if value % 10 == 1 then
                    local gId = acFyjhVoApi:getGidByValue(value)
                    if acFyjhVoApi:checkGoldIsGet(gId) == false then
                        local gCfg = acFyjhVoApi:getGoldCfg(gId)
                        if gCfg then
                            local gSp = G_addSp(self.mapLayer, ccp(posX, posY), "acFyjh_pic_"..gCfg.pic..".png", {noTouch=true, anchorCcp=ccp(gCfg.anchor[1], gCfg.anchor[2]), childNum=propChildNum, tag=self.goldSpTag+y*100+x})
                            table.insert(self.goldSpTb, gSp)
                            gSp:setRotation(gCfg.angle)
                            if gCfg.h == 1 then
                                gSp:setFlipX(true)
                            end
                            if gCfg.v == 1 then
                                gSp:setFlipY(true)
                            end
                        end
                    end
                end
            end

            -- 判断是否有特殊道具
            local specialPropId = acFyjhVoApi:checkMapSpecialProp(x,y)
            if specialPropId > 0 then
                local sType, direct = acFyjhVoApi:getSpecialPropType(specialPropId)
                local propSp = G_addSp(self.mapLayer, ccp(posX, posY), "acFyjh_gameProp_"..sType..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=propChildNum+1, tag=self.specialSpTag+y*100+x})
                if sType == 1 and direct == 2 then
                    propSp:setRotation(90)
                end
            end
        end        
    end
end

function acFyjhGameDialog:refreshOneCell(x,y,passFlag)
    
    if G_isNull(self.mapLayer) == true then
        do return end
    end

    local cellSp = tolua.cast(self.mapLayer:getChildByTag(y*100+x), "CCSprite")
    if cellSp then
        local status = passFlag == true and 0 or acFyjhVoApi:getMapCellStatus(x,y)
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acFyjh_mapCell"..status..".png")
        if frame then
            cellSp:setDisplayFrame(frame)
            if status == 0 then
                self.mapLayer:reorderChild(cellSp,0)
            end
            self:setCellStatus(x,y,status)
        end
    end
end

function acFyjhGameDialog:openHandler(x,y,callBack)
    
    local specialPropId = acFyjhVoApi:checkMapSpecialProp(x,y)
    local function rCallBack(flag)
        self.costNum = self.costNum + 1
        self:refreshCostNumLb()
        
        -- 后端返回错误码，需要处理
        if flag == false then
            do return end
        end

        -- 开始播放动画
        self.openFlag = true

        local function openCallBack()
            local function checkCb()
                if callBack then
                    callBack()
                end
                self.openFlag = nil
            end
            self:checkNewGoldGet(checkCb)
        end
        self:openAction(x,y,openCallBack,specialPropId)
    end
    local idx = {x,y}
    local gid, gids = acFyjhVoApi:getOpenWithGids(x,y)
    -- print("x,y ========",x,y,acFyjhVoApi:xyToIndex(x,y),specialPropId)
    -- G_dayin(gid)
    -- G_dayin(gids)
    acFyjhVoApi:requestOpen(rCallBack,idx,gid,gids)
end

function acFyjhGameDialog:chanziAciton(x,y,delayT,acitonCb)

    local posX, posY = self:getCellPos(x,y)
    local chanziPicHead = "acFyjh_eff_chanzi_1_"
    local chanziPicNum = 9
    local chanziFrameTime = 0.033

    if self:getCellStatus(x,y) == 3 then -- 坚硬石块最后一击
        chanziPicHead = "acFyjh_eff_chanzi_2_"
        chanziPicNum = 15
    end

    local function chanziCallBack()
        if acitonCb then
            acitonCb()
        end
    end
    -- blendInfo={GL_SRC_ALPHA,GL_ONE}
    G_addOneEff(self.mapLayer, ccp(posX, posY), chanziPicNum, chanziPicHead, {delay = chanziFrameTime, childNum=15, isblend=false, isOne=true, callBack=chanziCallBack, delayTime1=delayT})

    return chanziPicNum*chanziFrameTime
end

function acFyjhGameDialog:suiAciton(x,y,delayT,acitonCb,passFlag)

    -- 格子已挖开或者是禁区
    if self:getCellStatus(x,y) <= 0 and passFlag ~= true then
        if acitonCb ~= nil then
            local cellSp = tolua.cast(self.mapLayer:getChildByTag(y*100+x), "CCSprite")
            if cellSp then
                local function suiCallBack()
                    if acitonCb then
                        acitonCb()
                    end
                end
                local suiDelay = CCDelayTime:create((delayT or 0)+0.1*10+0.01-0.1)
                local acFunc = CCCallFunc:create(suiCallBack)
                local seq = G_getActionSequence({suiDelay,acFunc})
                cellSp:runAction(seq)
            end
        end
        do return end
    end

    local posX, posY = self:getCellPos(x,y)
    local suiPicHead = "acFyjh_eff_sui_1_"
    if self:getCellStatus(x,y) == 3 then -- 坚硬石块最后一击
        suiPicHead = "acFyjh_eff_sui_2_"
    end

    local suiSp = G_addSp(self.mapLayer, ccp(posX, posY), suiPicHead.."1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=14, opacity=0})

    local suiDelay = (delayT or 0) - 0.1
    if suiDelay < 0 then
        suiDelay = 0
    end

    local cellSp = tolua.cast(self.mapLayer:getChildByTag(y*100+x), "CCSprite")
    if cellSp then
        local refreshDelay = CCDelayTime:create(suiDelay)
        local function refreshCallBack()
            -- 刷新格子显示
            self:refreshOneCell(x,y,passFlag)
        end
        local acFunc = CCCallFunc:create(refreshCallBack)
        cellSp:runAction(CCSequence:createWithTwoActions(refreshDelay,acFunc))
    end

    local function suiCallBack()
        if G_isNull(suiSp) == false then
            suiSp:removeFromParentAndCleanup(true)
            suiSp = nil
        end
        if acitonCb then
            acitonCb()
        end
    end
    
    local suiDelay = CCDelayTime:create(suiDelay)
    local fade1 = CCFadeTo:create(0.01,255)
    local suiFrameTime = passFlag == true and 0.07 or 0.1
    local acSui = G_getImageSequenceAnimate(suiPicHead,1,10, suiFrameTime)
    local fade2 = CCFadeTo:create(0.01,0)
    local acFunc = CCCallFunc:create(suiCallBack)
    local seq = G_getActionSequence({suiDelay,fade1,acSui,fade2,acFunc})
    suiSp:runAction(seq)
end

-- 正常挖掘
function acFyjhGameDialog:openAction(x,y,acitonCb,specialPropId)
    local function chanziCallBack()
        -- 地块已经挖开，判断是否有炸弹
        if acFyjhVoApi:getMapCellStatus(x,y) == 0 then
            local function rockCallBack()
                if acitonCb then
                    acitonCb()
                end
            end
            -- 判断是否有特殊道具
            self:rockOrBombHandler(x,y,rockCallBack,specialPropId)
        else
            if acitonCb then
                acitonCb()
            end
        end
    end
    local delayChanzi = self:chanziAciton(x,y,nil,chanziCallBack)
    self:suiAciton(x,y,delayChanzi+0.1)
end

-- 挖到火箭或炸弹
function acFyjhGameDialog:rockOrBombHandler(x,y,cb,specialPropId)
    -- print("rockOrBombHandler 1 specialPropId == ", specialPropId)
    if specialPropId and specialPropId > 0 then
        local sType, direct = acFyjhVoApi:getSpecialPropType(specialPropId)
        -- print("rockOrBombHandler 2 sType, direct == ", sType, direct)
        local propSp = tolua.cast(self.mapLayer:getChildByTag(self.specialSpTag+y*100+x), "CCSprite")
        if propSp then

            local beforeDelayTime = 0.5

            self.mapLayer:reorderChild(propSp, 15)

            if sType == 1 then -- 火箭

                local rockDelayTime = 0.35 + beforeDelayTime
                local propDelayT = CCDelayTime:create(rockDelayTime)
                local function removePropHander()
                    if G_isNull(propSp) == false then
                        propSp:removeFromParentAndCleanup(true)
                        propSp = nil
                    end
                end
                local propFunc = CCCallFunc:create(removePropHander)
                propSp:runAction(G_getActionSequence({propDelayT,propFunc}))

                local function suiCb()
                    if cb then
                        cb()
                    end
                end
                local rowNum = acFyjhVoApi:getRowNum()
                if direct == 1 then -- 横向
                    -- 左
                    G_addOneEff(self.mapLayer, ccp(G_getPx(propSp), G_getPy(propSp)), 11, "acFyjh_eff_rock_", {anchorCcp=ccp(0.92,0.5), delay=0.1, childNum=20, isblend=false, isOne=true, delayTime1=beforeDelayTime})
                    -- 右
                    local sp = G_addOneEff(self.mapLayer, ccp(G_getPx(propSp), G_getPy(propSp)), 11, "acFyjh_eff_rock_", {anchorCcp=ccp(0.92,0.5), delay=0.1, childNum=20, isblend=false, isOne=true , delayTime1=beforeDelayTime})
                    sp:setRotation(180)

                    local lastX = x > 4 and 1 or rowNum
                    for i = 1, rowNum, 1 do
                        local x1 = x-i -- 往左遍历
                        local x2 = x+i -- 往右遍历
                        local tmpCb1, tmpCb2 = nil, nil
                        if x1 == lastX then
                            tmpCb1 = suiCb
                        elseif x2 == lastX then
                            tmpCb2 = suiCb
                        end
                        if x1 >= 1 then
                            self:suiAciton(x1,y,rockDelayTime+0.1*i,tmpCb1)
                        end
                        if x2 <= rowNum then 
                            self:suiAciton(x2,y,rockDelayTime+0.1*i,tmpCb2)
                        end
                    end
                elseif direct == 2 then -- 纵向
                    -- 上
                    local sp1 = G_addOneEff(self.mapLayer, ccp(G_getPx(propSp), G_getPy(propSp)), 11, "acFyjh_eff_rock_", {anchorCcp=ccp(0.92,0.5), delay=0.1, childNum=20, isblend=false, isOne=true, delayTime1=beforeDelayTime})
                    sp1:setRotation(90)
                    -- 下
                    local sp2 = G_addOneEff(self.mapLayer, ccp(G_getPx(propSp), G_getPy(propSp)), 11, "acFyjh_eff_rock_", {anchorCcp=ccp(0.92,0.5), delay=0.1, childNum=20, isblend=false, isOne=true, delayTime1=beforeDelayTime})
                    sp2:setRotation(270)

                    local lastY = y > 4 and 1 or rowNum
                    for i = 1, rowNum, 1 do   
                        local y1 = y-i -- 往上遍历
                        local y2 = y+i -- 往下遍历
                        local tmpCb1, tmpCb2 = nil, nil
                        if y1 == lastY then
                            tmpCb1 = suiCb
                        elseif y2 == lastY then
                            tmpCb2 = suiCb
                        end
                        if y1 >= 1 then 
                            self:suiAciton(x,y1,rockDelayTime+0.1*i,tmpCb1)
                        end
                        if y2 <= rowNum then 
                            self:suiAciton(x,y2,rockDelayTime+0.1*i,tmpCb2)
                        end
                    end
                end
            elseif sType == 2 then -- 炸弹
                local beforeDelayTime = 1
                local function bombCallBack()
                    if G_isNull(propSp) == false then
                        propSp:removeFromParentAndCleanup(true)
                        propSp = nil
                    end
                    if cb then
                        cb()
                    end
                end
                local bombDelayT = CCDelayTime:create(beforeDelayTime)
                local bombAction = G_getImageSequenceAnimate("acFyjh_eff_bomb_", 1, 12, 0.1)
                local fade1 = CCFadeOut:create(0.01)
                local bombDelay = CCDelayTime:create(0.49)
                local acFunc = CCCallFunc:create(bombCallBack)
                propSp:runAction(G_getActionSequence({bombDelayT,bombAction,fade1,bombDelay,acFunc}))

                -- 炸周围的格子
                for m = x-1, x+1, 1 do
                    for n = y-1, y+1, 1 do
                        self:suiAciton(m,n,0.8+beforeDelayTime)
                    end
                end
            end
        end
    else
        if cb then
            cb()
        end
    end
end

function acFyjhGameDialog:autoOpenHandler()

    if self:checkCanRefresh() == false then
        if G_isNull(self.forbidLayer) == false then
            self.forbidLayer:removeFromParentAndCleanup(true)
            self.forbidLayer = nil
        end
        do return end
    end

    if acFyjhVoApi:checkCurMapIsPass() == true then
        self.autoStartTime = nil
    end

    if acFyjhVoApi:checkIsDisplayStatus() == true then
        G_showTipsDialog(getlocal("activity_kuangnuzhishi_endToReward"))
        self.autoStartTime = nil
    else
        local costItem = acFyjhVoApi:getCostItem()
        if acFyjhVoApi:getPropNum(costItem.key) < 1 then
            self.autoStartTime = nil
            G_showTipsDialog(getlocal("noenough_prop1"))
        end
    end

    if self.autoStartTime == nil then
        if G_isNull(self.forbidLayer) == false then
            self.forbidLayer:removeFromParentAndCleanup(true)
            self.forbidLayer = nil
        end
        do return end
    end
        
    if G_isNull(self.forbidLayer) == true then
        self.forbidLayer = CCLayer:create()
        self.forbidLayer:setContentSize(CCSizeMake(G_SW,G_SH))
        self.forbidLayer:setPosition(0,0)
        self.bgLayer:addChild(self.forbidLayer, 20)

        local function forbidHandler()
            self.autoStartTime = nil
            if G_isNull(self.forbidLayer) == false then
                self.forbidLayer:removeFromParentAndCleanup(true)
                self.forbidLayer = nil
            end
        end
        local touchSp = G_addScale9Sp(self.forbidLayer, ccp(0,0), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=8, callFun=forbidHandler, opacity=55})
        touchSp:setVisible(false)
    end

    local x, y = acFyjhVoApi:getOneCanOpenCell()
    -- print("auto ---> x,y === ",x,y)
    if x == nil and y == nil then
        self.autoStartTime = nil
        do return end
    end

    local function openCallBack()
        self:autoOpenHandler()
    end
    self:openHandler(x, y, openCallBack)
end

-- 检测是否有新宝贝获取
function acFyjhGameDialog:checkNewGoldGet(cb)
    if G_isNull(self.mapLayer) == true then
        do return end
    end
    
    local needRemoveTb = {}
    for k, v in pairs(self.goldSpTb) do
        if G_isNull(v) == false then
            local tag = v:getTag() - self.goldSpTag
            local x = tag % 100
            local y = math.floor(tag / 100)
            local gId = acFyjhVoApi:getGidByValue(acFyjhVoApi:getMapCellValue(x, y))
            -- print("checkNewGoldGet === ",k,v:getTag(),x,y,gId,acFyjhVoApi:checkGoldIsGet(gId))
            -- 已获得，但是地图上还有，需要播放获得动画
            if acFyjhVoApi:checkGoldIsGet(gId) == true then

                -- 已获得的宝贝，需要移除
                table.insert(needRemoveTb, 1, k)

                self.mapLayer:reorderChild(v, 10)

                local delayTime = 0.2
                self:addShakeAction(v,delayTime)

                G_addOneEff(v, ccp(G_getW(v)/2,G_getH(v)/2), 10, "acFyjh_eff_glow_1_", {childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true,delayTime1=delayTime})

                local targetPos = self:getTargetSpPos(gId)
                if targetPos then
                    local moveDelay = CCDelayTime:create(0.6+delayTime)
                    local move1 = CCMoveTo:create(0.4, targetPos)
                    local function anchorHandler()
                        if G_isNull(v) == false then
                            v:setRotation(0)
                            v:setFlipX(false)
                            v:setFlipY(false)
                            v:setAnchorPoint(ccp(0.5,0.5))
                        end
                    end
                    local anchorFunc = CCCallFunc:create(anchorHandler)
                    local function showGlowHandler()
                        self:refreshScoreLb()
                        local function glowCallBack()
                            self:checkShowPassHandler()
                            if cb then
                                cb()
                            end
                        end
                        G_addOneEff(v, ccp(G_getW(v)/2,G_getH(v)/2), 10, "acFyjh_eff_glow_1_", {childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=glowCallBack})
                    end
                    local showGlowFunc = CCCallFunc:create(showGlowHandler)
                    local seq = G_getActionSequence({moveDelay,anchorFunc,move1,showGlowFunc})
                    v:runAction(seq)
                end
            end
        end
    end

    if #needRemoveTb > 0 then
        for k, v in pairs(needRemoveTb) do
            local sp = self.goldSpTb[v]
            if G_isNull(sp) == false then
                sp:setTag(0)
            end
            table.remove(self.goldSpTb, v)
        end
    else
        if cb then
            cb()
        end
    end
end

function acFyjhGameDialog:addShakeAction(sp,delayTime)
    if G_isNull(sp) == true then
        do return end
    end
    local delayT = CCDelayTime:create(delayTime or 0)
    local scale1 = CCScaleTo:create(0.2, 0.9) -- 0.2
    local rotate1 = CCRotateTo:create(0.2, 0)
    local spawn1 = CCSpawn:createWithTwoActions(scale1, rotate1)
    local scale2 = CCScaleTo:create(0.1, 1) -- 0.3
    local rotate2 = CCRotateTo:create(0.1, 5)
    local spawn2 = CCSpawn:createWithTwoActions(scale2, rotate2)
    local scale3 = CCScaleTo:create(0.1, 1) -- 0.4
    local rotate3 = CCRotateTo:create(0.1, -5)
    local spawn3 = CCSpawn:createWithTwoActions(scale3, rotate3)
    local scale4 = CCScaleTo:create(0.1, 1) -- 0.5
    local rotate4 = CCRotateTo:create(0.1, 10)
    local spawn4 = CCSpawn:createWithTwoActions(scale4, rotate4)
    local scale5 = CCScaleTo:create(0.1, 1) -- 0.6
    local rotate5 = CCRotateTo:create(0.1, -10)
    local spawn5 = CCSpawn:createWithTwoActions(scale5, rotate5)
    local scale6 = CCScaleTo:create(0.4, self:getTargetScale()) -- 1.0
    local rotate6 = CCRotateTo:create(0.4, 0)
    local spawn6 = CCSpawn:createWithTwoActions(scale6, rotate6)
    local seq = G_getActionSequence({delayT,spawn1,spawn2,spawn3,spawn4,spawn5,spawn6})
    sp:runAction(seq)
end

function acFyjhGameDialog:getTargetSpPos(gId)
    local pos = nil
    if G_isNull(self.targetLayer) == false then
        local gSp = tolua.cast(self.targetLayer:getChildByTag(1000+gId), "CCSprite")
        if gSp then
            pos = ccp(gSp:getPositionX(), gSp:getPositionY())
        end
    end
    return pos
end

function acFyjhGameDialog:showTargetLayerGlow(cb)

    if G_isNull(self.targetLayer) == true then
        do return end
    end

    self:startForbidTouch()

    local function glowCallBack()
        if cb then
            cb()
        end
        self:cancelForbidTouch()
    end
    G_addOneEff(self.targetLayer, ccp(G_SW/2,G_SH-260), 10, "acFyjh_eff_glow_2_", {childNum=20, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=glowCallBack, scale=2})

    -- 通关了，未挖开的格子都直接挖开（不显示铲子）
    for i = 1, acFyjhVoApi:getCfg("boxNum"), 1 do
        local x, y = acFyjhVoApi:indexToXy(i)
        local status = acFyjhVoApi:getMapCellStatus(x, y)
        if status > 0 then 
            self:suiAciton(x, y, 0, nil, true)
        end
    end
end

function acFyjhGameDialog:checkShowPassHandler()
    if acFyjhVoApi:checkCurMapIsPass() == true then
        local function glowCallBack()
            acFyjhVoApi:showPassRwdSD(self.layerNum+1,self,self.chapterId,self.mapId)    
        end
        self:showTargetLayerGlow(glowCallBack)
        return true
    end
    return false
end

function acFyjhGameDialog:testGoldHandler()
    G_showLoginLoading(10,false)
    local gidTb, gidCellTb = nil, nil
    for k, v in pairs(self.goldSpTb) do
        local tag = v:getTag() - self.goldSpTag
        local x = tag % 100
        local y = math.floor(tag / 100)
        local gId = acFyjhVoApi:getGidByValue(acFyjhVoApi:getMapCellValue(x, y))
        if acFyjhVoApi:checkGoldIsGet(gId) == false then
            local allList = acFyjhVoApi:getGoldAllCellIdList(gId)
            -- print("allList ===")
            -- G_dayin(allList)
            local canGet = true
            for kk, vv in pairs(allList) do
                local x2, y2 = acFyjhVoApi:indexToXy(vv)
                -- print("x2, y2 == ",x2, y2, self:getMapCellStatus(x2, y2),vv,tmpIdTb[tostring(vv)])
                -- 未打开并且这次也不会打开，则此宝贝此次无法获得
                if acFyjhVoApi:getMapCellStatus(x2, y2) ~= 0 then
                    canGet = false
                    do break end
                end
                -- print("canGet == ",canGet)
            end
            -- 此次会获得
            if canGet == true then
                if gidTb == nil then
                    gidTb = {}
                end
                table.insert(gidTb, gId)
                if gidCellTb == nil then
                    gidCellTb = {}
                end
                table.insert(gidCellTb, allList)
            end
        end
    end
    if gidTb and gidCellTb then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fyjh then
                acFyjhVoApi:updateData(sData.data.fyjh)
                self:checkNewGoldGet()
                G_cancleLoginLoading()
            end
        end
        socketHelper:acFyjh_repair(requestCallBack,gidTb,gidCellTb)
    else
        G_cancleLoginLoading()
    end
end

function acFyjhGameDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function acFyjhGameDialog:dispose()
    -- base:removeFromNeedRefresh(self)
    G_displayAllCommonDialog()
    eventDispatcher:dispatchEvent("acFyjh.main.refresh")

    G_rp("public/acFyjh/acFyjhEffImage1")
    G_rp("public/acFyjh/acFyjhEffImage2")
    G_rj("public/acFyjh/acFyjh_bkg2.jpg")
end