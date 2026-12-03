-- 组装飞艇 组将页签
acZzftTab1=commonDialog:new()

function acZzftTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.showAreaRewardFlag = false

    G_ap("public/acYjxd/acYjxdPlist3")
    return nc
end

function acZzftTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.fragmentSize = CCSizeMake(120, 120)
    self.bgMainH = 610

    local sx = 0
    local sy = -8
    self.fragmentPosTb = {
        -- 1-1 ~ 1-5
        ccp(63+sx, self.bgMainH-60+sy),
        ccp(183+sx, self.bgMainH-60+sy),
        ccp(303+sx, self.bgMainH-60+sy),
        ccp(423+sx, self.bgMainH-60+sy),
        ccp(543+sx, self.bgMainH-60+sy),
        -- 2-1 ~ 2-5
        ccp(63+sx, self.bgMainH-180+sy),
        ccp(183+sx, self.bgMainH-180+sy),
        ccp(303+sx, self.bgMainH-180+sy),
        ccp(423+sx, self.bgMainH-180+sy),
        ccp(543+sx, self.bgMainH-180+sy),
        -- 3-1 ~ 3-5
        ccp(63+sx, self.bgMainH-300+sy),
        ccp(183+sx, self.bgMainH-300+sy),
        ccp(303+sx, self.bgMainH-300+sy),
        ccp(423+sx, self.bgMainH-300+sy),
        ccp(543+sx, self.bgMainH-300+sy),
        -- 4-1 ~ 4-5
        ccp(63+sx, self.bgMainH-420+sy),
        ccp(183+sx, self.bgMainH-420+sy),
        ccp(303+sx, self.bgMainH-420+sy),
        ccp(423+sx, self.bgMainH-420+sy),
        ccp(543+sx, self.bgMainH-420+sy),
        -- 5-1 ~ 5-5
        ccp(63+sx, self.bgMainH-540+sy),
        ccp(183+sx, self.bgMainH-540+sy),
        ccp(303+sx, self.bgMainH-540+sy),
        ccp(423+sx, self.bgMainH-540+sy),
        ccp(543+sx, self.bgMainH-540+sy),
    }

    self:initTableView()

    return self.bgLayer
end

function acZzftTab1:initTableView()
    -- 背景图
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acZzft/ac_zzft_tab1_bkg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    self.fData = acZzftVoApi:getFragmentData()

    -- 活动时间
    local timeStr1 = acZzftVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=12})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 5, "ac_zzft_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})

    -- 拼图部分
    self:refreshMainContent()
    -- 按钮的部分
    self:addBottomInfo()

    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})
end

-- 判断某个拼图是不是需要展示特效
function acZzftTab1:checkShowEff(oldData, newData, pKey)
    local showFlag = false
    if oldData and oldData[pKey] == 0 and newData and newData[pKey] == 1 then
        showFlag = true
    end
    return showFlag
end

function acZzftTab1:refreshMainContent(checkShowFlag)
    if self.mainBg and tolua.cast(self.mainBg, "LuaCCScale9Sprite") then
        self.mainBg:removeFromParentAndCleanup(true)
        self.mainBg = nil
    end
    local bgY = G_SH-887
    local bgW = self.fragmentSize.width*5

    local vo=acZzftVoApi:getAcVo()
	local totalPicNum = acZzftVoApi:getFragmentTotalNum()
    local aType = acZzftVoApi:getSelectType()
    local bgPic = "public/acZzft/ac_zzft_aBg1.png"
    if aType then
        bgPic = "public/acZzft/ac_zzft_aBg"..aType..".png"
    end
    local mainBg = G_addSp_noPlist(self.bgLayer,bgPic,ccp(G_SW/2, bgY),{anchorCcp=ccp(0.5, 0), childNum=2})
    self.mainBg = mainBg

    local allAreaCfg = acZzftVoApi:getAreaCfgByKey()
    local totalAreaNum = SizeOfTable(allAreaCfg)

    local titleStr = getlocal("ac_zzft_lb_selectAirship")

    if aType == nil then -- 需要选飞艇
        for i = 1, totalPicNum, 1 do
            local picStr = "ac_zzft_drakPic.png"
            G_addSp(mainBg, self.fragmentPosTb[i], picStr, {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=1})
        end

        local descBg = G_addSp(mainBg, ccp(G_getW(mainBg)/2, self.bgMainH - self.fragmentSize.height*2 - 10), "ac_zzft_descBg.png", {anchorCcp=ccp(0.5, 1), opacity=255, childNum=2})

        local descSelect = G_addWrapLb(descBg, getCenterPoint(descBg), getlocal("ac_zzft_lb_selectDesc"), G_getLS(24,20), G_getW(descBg)-20, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1, fColor=ccc3(247, 193, 127)})

        local btnStr = getlocal("serverCompetition_rank_to_reward")
        local function showRFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function confirmCallBack(airShipType)

                local function reqCallFunc()
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                        self:refreshMainContent()
                    end
                end
                acZzftVoApi:selectType(airShipType, reqCallFunc)
            end

            acZzftVoApi:showSelectATypeSD(self.layerNum+1, confirmCallBack)
        end
        G_addBtn(mainBg, self.layerNum, ccp(descBg:getPositionX(), descBg:getPositionY()-G_getH(descBg)-10), btnStr, "newUI_btn5.png", "newUI_btn5.png", showRFunc, {anchorCcp=ccp(0.5, 1), childNum=2})
    else
        titleStr = warAirShipVoApi:getAirShipName("a"..aType)
        if self.showAreaRewardFlag == true then -- 展示区块奖励
            for i = 1, totalAreaNum-1, 1 do
                local function touchFunc()
                    
                end
                self:showAreaRewardById(allAreaCfg[i].areaID, touchFunc, 2)
            end
        else
            local fData = acZzftVoApi:getFragmentData()
            for i = 1, totalPicNum, 1 do
                local aKey = "A"..i
                local picStr = "ac_zzft_drakPic.png"
                local sp = G_addSp(mainBg, self.fragmentPosTb[i], picStr, {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=1})
                if fData and fData[aKey] == 1 then
                    local function hidePic()
                        sp:setOpacity(0)
                    end
                    if checkShowFlag == true then
                        local showFlag = self:checkShowEff(self.fData, fData, aKey)
                        if showFlag == true then
                            G_addOneEff(mainBg, self.fragmentPosTb[i], 8, "ac_zzft_picEff_", {startIdx = 1,isOne = true, delay = 0.1, scale = 1, childNum=3, isblend=false, callBack=hidePic})
                        else
                            hidePic()
                        end
                    else
                        hidePic()
                    end
                else
                    sp:setOpacity(255)
                end
            end
            self.fData = fData
            -- 区域奖励的处理
            local maxAreaId = allAreaCfg[totalAreaNum].areaID
            local maxAreaStatus = acZzftVoApi:getAreaRewardStatus(maxAreaId)
            if maxAreaStatus == 0 then
                local function touchFunc()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function getRCallFunc()
                        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                            self:refreshMainContent()
                        end
                    end
                    -- 领区块奖励
                    acZzftVoApi:getAReward(maxAreaId, getRCallFunc)
                end
                self:showAreaRewardById(maxAreaId, touchFunc, 5, true)
            else
                for k, v in pairs(allAreaCfg) do
                    --  0 -- 可领取   1 -- 已领取  2 没拼完
                    local rStatus = acZzftVoApi:getAreaRewardStatus(v.areaID)
                    if rStatus == 0 then
                        local function touchFunc()
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
    
                            local function getRCallFunc()
                                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                                    self:refreshMainContent()
                                end
                            end
                            -- 领区块奖励
                            acZzftVoApi:getAReward(v.areaID, getRCallFunc)
                        end
                        self:showAreaRewardById(v.areaID, touchFunc, 5, true)
                    end
                end
            end
        end
    end

    -- 飞艇名字标题
    local titleBg = G_addSp(mainBg, ccp(-18, G_getH(mainBg)+5), "ac_zzft_aNameBg.png", {anchorCcp=ccp(0, 0)})
    G_addLb(titleBg, ccp(25, G_getH(titleBg)/2), titleStr, G_getLS(22, 20), {anchorCcp=ccp(0, 0.5)})
    
    local btnY = G_getH(mainBg) + 45
    local lbY = G_getH(mainBg) + 5
    local function btnTopHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if aType == nil then -- 需要选飞艇
            G_showTipsDialog(getlocal("ac_zzft_lb_tipsSelect"))
            do return end
        end

        if tag == 3 then -- 全亮奖励预览
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 450), nil, nil, {}, {allAreaCfg[totalAreaNum].r}, getlocal("ac_jjhd_award"))            
        elseif tag == 4 then
            if self.showAreaRewardFlag == true then
                self.showAreaRewardFlag = false
            else
                self.showAreaRewardFlag = true

            end
            self:refreshMainContent()
        end
    end

    -- 全亮奖励
    local allLightBtn = G_addBtn(mainBg, self.layerNum, ccp(bgW - 60, btnY), "", "ac_zzft_btnAllR.png", "ac_zzft_btnAllR.png", btnTopHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=3})
    G_addWrapLb(allLightBtn, ccp(G_getW(allLightBtn)/2, 0), getlocal("ac_zzft_lb_btnAll"), G_getLS(20,18), G_getW(allLightBtn), {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})

    -- 区域奖励
    local btnPic
    local btnStr
    if self.showAreaRewardFlag == true then
        btnPic = "ac_zzft_btnRet.png"
        btnStr = getlocal("coverFleetBack")
    else
        btnPic = "ac_zzft_btnAR.png"
        btnStr = getlocal("ac_zzft_lb_btnArea")
    end
    local areaBtn = G_addBtn(mainBg, self.layerNum, ccp(bgW - 160, btnY), "", btnPic, btnPic, btnTopHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=4})

    G_addWrapLb(areaBtn, ccp(G_getW(areaBtn)/2, 0), btnStr, G_getLS(20,18), G_getW(areaBtn), {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})

end

-- 展示某个区域可获得的奖励
function acZzftTab1:showAreaRewardById(aKey, touchFunc, bgTouchNum, needRotation)
    local areaSp
    local eachLineNum = 5
    
    local areaCfg = acZzftVoApi:getAreaCfgByKey(aKey)
    local groupCfg = areaCfg.group
    local beginId = groupCfg[1] -- 左上角
    local endId = groupCfg[#groupCfg] -- 右下角

    for i = 1, #groupCfg, 1 do
        local picStr = "ac_zzft_drakPic.png"
        G_addSp(self.mainBg, self.fragmentPosTb[groupCfg[i]], picStr, {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=2})
    end

    local xIndex_begin = beginId%eachLineNum == 0 and eachLineNum or beginId%eachLineNum
    local xIndex_end = endId%eachLineNum == 0 and eachLineNum or endId%eachLineNum

    local beginX = (xIndex_begin-1)*self.fragmentSize.width
    local beginY = self.bgMainH - (math.ceil(beginId/eachLineNum)-1)*self.fragmentSize.height

    local endX = (xIndex_end-1)*self.fragmentSize.width+self.fragmentSize.width
    local endY = self.bgMainH - (math.ceil(endId/eachLineNum)-1)*self.fragmentSize.height - self.fragmentSize.height

    local aW = (endX - beginX) + 10
    local aH = (beginY - endY) + 10

    local function bgClick()
        touchFunc()
    end
    areaSp = G_addScale9Sp(self.mainBg, ccp(beginX+aW/2, beginY-aH/2), "ac_zzft_areaBg.png", CCRect(57,45,1,1), CCSizeMake(aW, aH), {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=bgTouchNum, layerNum=self.layerNum, callFun=bgClick})

    local propInfo = FormatItem(areaCfg.r)
    local beignX = (G_getW(areaSp) - self.fragmentSize.width*(SizeOfTable(propInfo)))/2 + (self.fragmentSize.width/2)
    local cY = G_getH(areaSp)/2
    for k, v in pairs(propInfo) do
        -- 奖励图标背景底
        local itemBgSp = G_addSp(areaSp, ccp(beignX, cY), "ac_zzft_itemLight.png", {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=1})
        -- 圈1
        local ring1 = G_addSp(areaSp, ccp(beignX, cY), "ac_zzft_itemRing1.png", {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=2})
        -- 圈2
        local ring2 = G_addSp(areaSp, ccp(beignX, cY), "ac_zzft_itemRing2.png", {anchorCcp=ccp(0.5, 0.5), opacity=255, childNum=3})

        if needRotation == true then
            local acArr=CCArray:create()
            local acRotate = CCRotateBy:create(2.5, -360)
            acArr:addObject(acRotate)
            local seq=CCRepeatForever:create(CCSequence:create(acArr))
            ring1:runAction(seq)

            local acArr2=CCArray:create()
            local acRotate2 = CCRotateBy:create(2.5, 360)
            acArr2:addObject(acRotate2)
            local seq2=CCRepeatForever:create(CCSequence:create(acArr2))
            ring2:runAction(seq2)
        end
        -- 奖励图标
        local iconW = 80
        local itemSp, itemScale = G_getItemIcon(v, iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        itemSp:setAnchorPoint(ccp(0.5, 0.5))
        itemSp:setPosition(ccp(beignX, cY))
        itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
        areaSp:addChild(itemSp,4)

        if v.type=="p" then
            G_showPropDetail2(v.key,itemSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
        end

        local numLb = G_addLb(areaSp, ccp(beignX+iconW/2-5, cY-iconW/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0), childNum=5})

        beignX = beignX + self.fragmentSize.width
    end

    return areaSp
end

function acZzftTab1:addBottomInfo()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local drawPropInfo = acZzftVoApi:getDrawPropInfo() -- 拼图道具配置
    local ownNum = acZzftVoApi:getAcItemNum(drawPropInfo.key)
    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 140), {anchorCcp=ccp(0.5, 0), opacity=0, childNum=3})
    self.bottomBg = bottomBg

    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local aType = acZzftVoApi:getSelectType()
        if aType == nil then -- 需要选飞艇
            G_showTipsDialog(getlocal("ac_zzft_lb_tipsSelect"))
            do return end
        end

        local propNum = acZzftVoApi:getAcItemNum(drawPropInfo.key)
        if propNum <= 0 then
            G_showTipsDialog(getlocal("ac_wxtm_lb3"))
            do return end
        end
        local leftPosNum = acZzftVoApi:getLeftNeedPropNum()
        if leftPosNum <= 0 then
            G_showTipsDialog(getlocal("ac_zzft_lb_tipsFinish"))
            do return end
        end

        local function lightFunc()
            local function reqCallBack()
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    self:refreshMainContent(true)
                    self:addBottomInfo()
                end
            end
            local function setPic(num)
                acZzftVoApi:lightPic(reqCallBack, num)
            end
            if tag == 1 then -- 单个放置            
                setPic(1)
            elseif tag == 2 then -- 批量放置
                -- 选择数量的弹板
                local maxUseNum = math.min(leftPosNum, propNum) 
                acZzftVoApi:showSelectNumSD(maxUseNum, self.layerNum+1, setPic)
            end
        end

        if self.showAreaRewardFlag == true then
            self.showAreaRewardFlag = false
            self:refreshMainContent()

            local delay = CCDelayTime:create(0.1)
            local callFunc=CCCallFuncN:create(lightFunc)
            local acArr = CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq = CCSequence:create(acArr)
            self.mainBg:runAction(seq)
        else
            lightFunc()
        end
    end

    local btnPic = "newUI_btn4.png"
    local btnY = G_is5x(190, 30)
    -- 单次放置按钮
    local btnSetOnce = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 142, btnY), getlocal("ac_zzft_lb_btnSetOnce"), "newUI_btn7.png", "newUI_btn7.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=1, ftag=11})

    -- 批量放置按钮
    local btnSetAll = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 142, btnY), getlocal("ac_zzft_lb_btnSetMult"), "newUI_btn8.png", "newUI_btn8.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=2, ftag=11})

    local btnScale = 225/G_getW(btnSetOnce)
    btnSetOnce:setScale(btnScale)
    btnSetAll:setScale(btnScale)

    local lb1 = btnSetOnce:getChildByTag(11)
    if lb1 and tolua.cast(lb1,"CCLabelTTF") then
        lb1:setScale(1/btnScale)
    end
    local lb2 = btnSetAll:getChildByTag(11)
    if lb2 and tolua.cast(lb2,"CCLabelTTF") then
        lb2:setScale(1/btnScale)
    end

    -- 拼图数量
    local iconSize = 50
    local nodeW = 0
    local iconY = 0

    local itemOwnNode = CCNode:create()
    itemOwnNode:setAnchorPoint(ccp(0.5, 0.5))
    self.bottomBg:addChild(itemOwnNode, 2)
    itemOwnNode:setPosition(ccp(G_getW(self.bottomBg)/2, btnY+30+iconSize/2-10))

    local itemIcon, iconScale = G_getItemIcon(drawPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    itemIcon:setAnchorPoint(ccp(0, 0.5))
    itemIcon:setPosition(ccp(nodeW, iconY))
    itemOwnNode:addChild(itemIcon, 1)
    nodeW = nodeW + iconSize + 5

    local itemNumLb=G_addLb(itemOwnNode, ccp(nodeW, iconY), "x"..ownNum, 20, {anchorCcp=ccp(0,0.5)})
    nodeW = nodeW + G_getW(itemNumLb)

    itemOwnNode:setContentSize(CCSizeMake(nodeW,1))
end

function acZzftTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:addBottomInfo()
    end
end

function acZzftTab1:dispose()
    G_rp("public/acYjxd/acYjxdPlist3")
    G_rj("public/acZzft/ac_zzft_tab1_bkg.jpg")
    G_rj("public/ac_newBkg.jpg")
    local aType = acZzftVoApi:getSelectType()
    if aType then
        G_rj("public/ac_zzft_aBg"..aType..".png")
    else
        G_rj("public/ac_zzft_aBg1.png")
    end

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

