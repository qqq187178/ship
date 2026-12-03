
-- 灭世机甲 控制室
mechaControlDialog=commonDialog:new()

function mechaControlDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTb = {}
    nc.selectFragmentTb = {{},{},{},{},{},{}}

    G_ap("public/mecha/mechaImage_control")
    G_ap("public/mecha/mechaImage_controlEffect")
    return nc
end

function mechaControlDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/mecha/mechaImage_control")
    G_rp("public/mecha/mechaImage_controlEffect")
    G_rj("public/mecha/mecha_controlBg.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
end

function mechaControlDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaControlDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_controlBg.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "mecha_control_info", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    self.selectIdx = 1

    local function refreshItemStatus(idx)
        self.oldSelectIdx = self.selectIdx
        -- print("refreshItemStatus",idx,self.oldSelectIdx)
        local item1 = tolua.cast(self.contentBg:getChildByTag(self.oldSelectIdx + 10), "CCSprite")
        if item1 then
            G_changeSprite(item1, "mecha_controlPic"..self.oldSelectIdx.."1.png")
        end
        local item2 = tolua.cast(self.contentBg:getChildByTag(idx + 10), "CCSprite")
        if item2 then
            G_changeSprite(item2, "mecha_controlPic"..idx.."2.png")
        end
    end

    local function clickControlHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 10
        if self.selectIdx ~= idx then
            refreshItemStatus(idx)
            self.selectIdx = idx
            -- print("self.selectIdx == ",self.selectIdx, self.oldSelectIdx)
            self:showSelectLayer()
        end
    end

    local posTb = {ccp(215,260), ccp(65,517),ccp(244,708),ccp(368,577),ccp(540,350),ccp(605,550)}
    local effPosTb = {ccp(180,200), ccp(100,100),ccp(104,255),ccp(292,160),ccp(130,140),ccp(65,75)}
    local effScaleTB = {1.3,0.8,1,1,1,0.65}
    local controlNum = SizeOfTable(mechaVoApi:getCfg("control"))
    for idx = 1, controlNum, 1  do
        local pic = idx == self.selectIdx and "mecha_controlPic"..idx.."2.png" or "mecha_controlPic"..idx.."1.png"
        local sp = G_addSp(self.contentBg, ccp(posTb[idx].x, G_SH-posTb[idx].y), pic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        sp:setTag(10 + idx)

        local touchNum = idx == 4 and 5 or 6
        local touchSp = G_addSp(sp, getCenterPoint(sp), pic, {layerNum=self.layerNum, touchNum=touchNum, callFun=clickControlHandler, anchorCcp=ccp(0.5,0.5), childNum=-1})
        touchSp:setTag(10 + idx)
        touchSp:setVisible(false)
            
        G_addOneEff(sp, effPosTb[idx], 10, "mecha_control_light", {scale=effScaleTB[idx], blendInfo={GL_SRC_ALPHA, GL_ONE}, delay = 0.1, childNum=1})
        local upEffSp = G_addSp(sp, effPosTb[idx], "mecha_control_upEffect1.png", {tag=20, scale=effScaleTB[idx], noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        G_setBlendFunc(upEffSp, GL_SRC_ALPHA, GL_ONE)
        upEffSp:setVisible(false)
    end

    self:refreshDeviceRedPoint()

    self:initBottomContent()
end

function mechaControlDialog:showUpEffect()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    local sp = tolua.cast(self.contentBg:getChildByTag(10 + self.selectIdx), "CCSprite")
    if sp then
        local effSp = tolua.cast(sp:getChildByTag(20), "CCSprite")
        if effSp then
            local action = G_getImageSequenceAnimate("mecha_control_upEffect", 1, 10, 0.1, false)
            local function endHandler( ... )
                if G_isNull(effSp) == false then
                    effSp:setVisible(false)
                end
            end
            local endFunc = CCCallFunc:create(endHandler)
            effSp:setVisible(true)
            effSp:runAction(G_getActionSequence({action, endFunc}))
        end
    end
end

function mechaControlDialog:refreshDeviceRedPoint()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.contentBg) == true then
        do return end
    end
    local controlNum = SizeOfTable(mechaVoApi:getCfg("control"))
    for idx = 1, controlNum, 1  do
        local sp = tolua.cast(self.contentBg:getChildByTag(10 + idx), "CCSprite")
        if sp then
            if mechaVoApi:checkDeviceCanUpgrade(idx) == true then
                local posY = G_getH(sp)*2/3
                if idx == 3 then
                    posY = posY + 40
                end
                G_addRedPointSp(sp,ccp(G_getW(sp)*2/3,posY))
            else
                G_removeRedPointSp(sp)
            end
        end
    end
end

function mechaControlDialog:initBottomContent()
    self.bottomBg = G_addSp_noPlist(self.contentBg, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5, 0), childNum=3})
    G_addWrapLb(self.bottomBg, ccp(G_getW(self.bottomBg)/2,G_getH(self.bottomBg)-50), getlocal("mecha_device_lvDesc"), G_getLS(22,18), G_SW-30, {fColor=G_weakWarningColor, anchorCcp=ccp(0.5,1), childNum=3, lbType="center", lbTypeV="top"})
    self:showSelectLayer()
end

function mechaControlDialog:showSelectLayer()

    if self.oldSelectIdx and self.layerTb[self.oldSelectIdx] then
        self.layerTb[self.oldSelectIdx]:setPositionX(-99999)
        self.layerTb[self.oldSelectIdx]:setVisible(false)
    end

    local layer = self.layerTb[self.selectIdx]
    if layer == nil then
        layer = CCLayer:create()
        layer:setPosition(0,0)
        self.bottomBg:addChild(layer, 4)
        self.layerTb[self.selectIdx] = layer

        self:initUpgradeContent(layer, self.selectIdx)
    end

    layer:setPositionX(0)
    layer:setVisible(true)
end

function mechaControlDialog:initUpgradeContent(layer, idx)

    local bgWidth, bgHeight = G_getW(self.bottomBg), G_getH(self.bottomBg)
    G_addScale9Sp(layer, ccp(bgWidth/2,bgHeight-80), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, 40), {anchorCcp=ccp(0.5,1), childNum=3})
    G_addWrapLb(layer, ccp(bgWidth/2,bgHeight-20), mechaVoApi:getDeviceName(idx), G_getLS(24,20), 210, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    G_addSp(layer, ccp(bgWidth-50, bgHeight-25), "mecha_talentPos"..idx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

    local startPosY = bgHeight - 75

    local curLv = mechaVoApi:getDeviceLv(idx)
    local nextLv = mechaVoApi:computeControlNextLv(idx,self.selectFragmentTb[idx]) or (curLv + 1)
    local curLvCfg = mechaVoApi:getDeviceCfg(idx, curLv)
    local nextLvCfg = mechaVoApi:getDeviceCfg(idx, nextLv)
    local curValue = curLvCfg ~= nil and curLvCfg.buffValue or 0
    local nextValue = nextLvCfg ~= nil and nextLvCfg.buffValue or 0
    local status = mechaVoApi:getDeviceStatus(idx) -- 当前升级状态  0=可升级 1=待突破 2=满级
    
    local fontWidth = 250
    local curLvLb = G_addWrapLb(layer, ccp(bgWidth/2-50,startPosY - 25), G_LV()..curLv, G_getLS(22,18), fontWidth, {anchorCcp=ccp(1,0.5), childNum=3, lbType="right", lbTypeV="center"})
    local nextLvLb = G_addWrapLb(layer, ccp(bgWidth/2+50,G_getPy(curLvLb)), G_LV()..nextLv, G_getLS(22,18), fontWidth, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
    local curDesc = getlocal("mecha_device_desc_"..idx, {curValue})
    local nextDesc = getlocal("mecha_device_desc_"..idx, {nextValue})
    local descLb = G_addWrapLb(layer, ccp(bgWidth/2+25,G_getPy(curLvLb) - 50), curDesc, G_getLS(20,16), fontWidth, {anchorCcp=ccp(1,0.5), childNum=3, lbType="center", lbTypeV="center"})
    local curValueStr = curValue
    local nextValueStr = nextValue
    if idx ~= 2 then
        curValueStr = (curValue*100).."%"
        nextValueStr = (nextValue*100).."%"
    end
    local curValueLb = G_addLb(layer, ccp(G_getPx(nextLvLb)+5,G_getPy(nextLvLb) - 50), curValueStr, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    local valueArrowSp = G_addSp(layer, ccp(G_getPx(curValueLb)+G_getW(curValueLb)+10, G_getPy(curValueLb)), "newUI_arrow2.png", {scale=0.5,noTouch=true, anchorCcp=ccp(0,0.5), childNum=3})
    local nextValueLb = G_addLb(layer, ccp(G_getPx(valueArrowSp)+G_getW(valueArrowSp)*valueArrowSp:getScale()+10,G_getPy(valueArrowSp)), nextValueStr, G_getLS(20,16), {fColor=G_ColorEquipGreen,anchorCcp=ccp(0,0.5)})
    if status == 2 then
        nextLvLb:setString(getlocal("donatePointMax"))
        valueArrowSp:removeFromParentAndCleanup(true)
        nextValueLb:setString(getlocal("donatePointMax"))
    else        
        G_addSp(layer, ccp(bgWidth/2, G_getPy(curLvLb)), "newUI_arrow2.png", {scale=0.5,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        if status == 1 then -- 突破
            curLvLb:setString(getlocal("heroMiniSter_lb33",{curLv}))
            nextLvLb:setString(getlocal("heroMiniSter_lb33",{curLvCfg.LvLimit}))
            descLb:setPositionY(G_getPy(descLb)+5)
            curValueLb:setPositionY(G_getPy(curValueLb)+5)
            valueArrowSp:removeFromParentAndCleanup(true)
            nextValueLb:removeFromParentAndCleanup(true)

            -- 展示突破所需道具
            local item = FormatItem(curLvCfg.icost)[1]
            local itemSp,tmp,itemNumLb = G_addItem(layer, self.layerNum, ccp(bgWidth/2,G_getPy(curLvLb)-110), 70, item, {touchNum=4, numSize=18, anchorCcp=ccp(0.5,0.5), isShowNum=true, isHideInfoPanelNum=true})
            local hasNum = mechaVoApi:getStorePropList(item.key)
            itemNumLb:setString(getlocal("ac_redbagback_lb3",{FormatNumber(hasNum), FormatNumber(item.num)}))
            if hasNum < item.num then
                itemNumLb:setColor(G_ColorRedFlower)
            end

            local function clickUpgradeHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if hasNum < item.num then
                    G_showTipsDialog(getlocal("noenough_prop1"))
                    do return end
                end
                local function upCallBack()
                    G_showLoginLoading()
                    self:refreshLayer()
                    self:resetGradeLayer()
                    self:refreshDeviceRedPoint()
                    self:showUpEffect()
                    G_cancleLoginLoading()
                end
                mechaVoApi:requestControlUp(upCallBack,idx)
            end
            G_addBtn(layer, self.layerNum, ccp(bgWidth/2, 35), getlocal("breakthrough"), "newUI_btn4.png","newUI_btn4.png", clickUpgradeHandler, {useBtn6=true,anchorCcp=ccp(0.5,0.5), touchNum=6})
        else -- 升级
            local timerBg = G_addScale9Sp(layer, ccp(bgWidth/2,G_getPy(nextValueLb)-25), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, 65), {anchorCcp=ccp(0.5,1), childNum=3})
            -- 展示升级经验进度
            local barPosX, barPosY = G_getW(timerBg)/2, 20
            local proBgSp = G_addSp(timerBg, ccp(barPosX, barPosY), "newUI_proBkg5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
            proBgSp:setScaleX(1.5)
            local proCur = AddProgramTimer(timerBg,ccp(barPosX, barPosY),211,222,nil,nil,"newUI_pro51.png",233,1.5,1,nil,nil,3)
            proCur:setPercentage(mechaVoApi:getDeviceCurExp(idx)/mechaVoApi:getDeviceMaxExp(idx)*100)
            local proNext = AddProgramTimer(timerBg,ccp(barPosX, barPosY),311,322,nil,nil,"newUI_pro52.png",333,1.5,1,nil,nil,2)
            proNext:setPercentage(0)
            local curExpLb = G_addLb(timerBg, ccp(G_getW(timerBg)/2-G_getW(proBgSp)*1.5/2,20+G_getH(proBgSp)/2+5), getlocal("mecha_control_exp")..mechaVoApi:getDeviceCurExp(idx), 20, {anchorCcp=ccp(0,0)})
            local maxExpLb = G_addLb(timerBg, ccp(G_getPx(curExpLb)+G_getW(curExpLb),G_getPy(curExpLb)+G_getH(curExpLb)/2), "/"..mechaVoApi:getDeviceMaxExp(idx), 20, {anchorCcp=ccp(0,0.5)})

            local function refreshProgramTimer()
                if self.selectFragmentTb[idx] then
                    local curExp = mechaVoApi:getDeviceCurExp(idx)
                    local addExp = mechaVoApi:computeControlPropExp(self.selectFragmentTb[idx])
                    curExpLb:setString(getlocal("mecha_control_exp")..(curExp+addExp))
                    if addExp > 0 then
                        curExpLb:setColor(G_ColorEquipGreen)
                    end
                    maxExpLb:setPosition(ccp(G_getPx(curExpLb)+G_getW(curExpLb),G_getPy(curExpLb)+G_getH(curExpLb)/2))
                    proNext:setPercentage((curExp+addExp)/mechaVoApi:getDeviceMaxExp(idx)*100)
                end
            end

            refreshProgramTimer()

            local function clickUpgradeHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if SizeOfTable(self.selectFragmentTb[idx]) < 1 then
                    G_showTipsDialog(getlocal("mecha_control_prompt2"))
                    do return end
                end
                local totalNum = 0
                for k,v in pairs(self.selectFragmentTb[idx]) do
                    totalNum = totalNum + v
                end
                local function confirm()
                    local function requestCallBack()
                        G_showLoginLoading()
                        self:resetLayer()
                        self:refreshDeviceRedPoint()
                        self:showUpEffect()
                        G_cancleLoginLoading()
                    end
                    mechaVoApi:requestControlUp(requestCallBack,idx,self.selectFragmentTb[idx])
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("mecha_control_prompt1",{totalNum}),nil,self.layerNum+1)
            end
            G_addBtn(layer, self.layerNum, ccp(bgWidth*3/4-15, 35), getlocal("upgradeBuild"), "newUI_btn4.png","newUI_btn4.png", clickUpgradeHandler, {useBtn6=true,anchorCcp=ccp(0.5,0.5), touchNum=6})

            local function clickSelectHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function operateCallBack(selectTb)
                    self.selectFragmentTb[idx] = selectTb
                    self:refreshLayer(true)
                end
                mechaVoApi:showControlSelectSD(self.layerNum+1,self,operateCallBack,self.selectFragmentTb[idx],idx)
            end
            G_addBtn(layer, self.layerNum, ccp(bgWidth/4+15, 35), getlocal("mecha_control_selectProp"), "newUI_btn5.png","newUI_btn5.png", clickSelectHandler, {useBtn6=true,anchorCcp=ccp(0.5,0.5), touchNum=6})
        end
    end
end

function mechaControlDialog:resetGradeLayer()
    for k, v in pairs(self.layerTb) do
        if mechaVoApi:getDeviceStatus(k) == 1 then -- 进阶的界面需要刷新
            if G_isNull(self.layerTb[k]) == false then
                self.layerTb[k]:removeFromParentAndCleanup(true)
                self.layerTb[k] = nil
            end
        end
    end
end

function mechaControlDialog:resetLayer()
    if self.selectFragmentTb then
        for k,v in pairs(self.selectFragmentTb) do
            if SizeOfTable(v) > 0 then
                if G_isNull(self.layerTb[k]) == false then
                    self.layerTb[k]:removeFromParentAndCleanup(true)
                    self.layerTb[k] = nil
                    self.selectFragmentTb[k] = {}
                end
            end
        end
    end
    self:showSelectLayer()
end

function mechaControlDialog:refreshLayer(noReset)
    local layer = self.layerTb[self.selectIdx]
    if G_isNull(layer) == false then
        layer:removeAllChildrenWithCleanup(true)
        if noReset ~= true then
            -- 刷新需要清空选择碎片
            self.selectFragmentTb[self.selectIdx] = {}
        end
        self:initUpgradeContent(layer, self.selectIdx)
    end
end

function mechaControlDialog:initTableView()
    
end