
-- 灭世机甲 部位强化 选择技能
mechaPartUpSkillDialog=commonDialog:new()

function mechaPartUpSkillDialog:new(mechaId,operateCallBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId
    nc.pageIdx = 1 -- 第几页对应第几组 完成几个部位的强化 就能选择对应idx的技能  强化完3个  就能选择1，2，3页的技能
    nc.pageLayerTb = {} -- 几个部位及个layer
    nc.skillBtnTb = {} -- 技能选择按钮集合(几个部位几个按钮)
    nc.skillIdx = 1 -- 选择第几个技能
    nc.operateFlag = nil
    nc.operateCallBack = operateCallBack

    G_ap("public/mecha/mechaImage_partUp_"..mechaId)
    G_ap("public/mecha/mechaImage_partUp_effSkill")

    if mechaId ~= "m2" then -- 复用几个技能图标
        G_ap("public/mecha/mechaImage_partUp_m2")
    end
    
    return nc
end

function mechaPartUpSkillDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rj("public/mecha/mecha_partUpSkillBg_"..self.mechaId..".jpg")
    G_rp("public/mecha/mechaImage_partUp_"..self.mechaId)
    if self.mechaId ~= "m2" then
        G_rp("public/mecha/mechaImage_partUp_m2")
    end

    self = nil

    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
    G_rp("public/mecha/mechaImage_partUp_effSkill")
end

function mechaPartUpSkillDialog:close()
    if self.operateFlag == true then
        self.operateCallBack()
    end
    self:close2()
end

function mechaPartUpSkillDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaPartUpSkillDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.contentBg and G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_partUpSkillBg_"..self.mechaId..".jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 2, "mecha_partUp_skillInfo", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local partPosTb = {ccp(541,G_SH-525),ccp(G_SW/2,G_SH-525),ccp(100,G_SH-290),ccp(541,G_SH-290),ccp(100,G_SH-525),}
    for mp=1,5,1 do
        local status = mechaVoApi:checkPartUpIsGrade(self.mechaId,mp) == true and 1 or 0
        local sp = G_addSp(self.contentBg, partPosTb[mp], "mecha_partUpSkill_part"..mp..status..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        if status == 1 then
            local effPic = mp == 2 and "mecha_partUp_effSkill1_" or "mecha_partUp_effSkill2_"
            local effSp = G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)), 15, effPic, {blendInfo={GL_SRC_ALPHA, GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5,1), childNum=1})
            if mp == 3 or mp == 4 then
                effSp:setPositionY(G_getPy(effSp)-8)
            else
                effSp:setPositionY(G_getPy(effSp)+16)
            end
            if mp == 1 then
                effSp:setFlipX(true)
            elseif mp == 3 then
                effSp:setFlipY(true)
            elseif mp == 4 then
                effSp:setFlipX(true)
                effSp:setFlipY(true)
            end
            G_addSp(sp, getCenterPoint(sp), "mecha_partUpSkill_part"..mp..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        end
    end

    local function clickResetHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if mechaVoApi:checkCanResetSkill(self.mechaId) == false then
            G_showTipsDialog(getlocal("mecha_partUp_prompt9"))
            do return end
        end

        local function confirm()
            local function requestCallBack()
                self.operateFlag = true
                for mp = 1, 5, 1 do
                    self:refreshSkillCheckFlag(mp)
                end
                self:refreshSkillInfo(self.pageIdx)
                self:refreshSkillTip(self.pageIdx)
                self:refreshPageBtnTip(self.pageIdx)
                playerVoApi:setGems(playerVoApi:getGems() - mechaVoApi:getCfg("reset"))
            end
            mechaVoApi:requestPartSkillReset(requestCallBack,self.mechaId)
        end
        local costItem = FormatItem(mechaVoApi:getCfg("resetProp"),nil,true)[1]
        local promptStr
        if mechaVoApi:getStorePropList(costItem.key) >= costItem.num then
            promptStr = getlocal("mecha_partUp_prompt8",{costItem.num})
        else
            promptStr = getlocal("mecha_partUp_prompt7",{mechaVoApi:getCfg("reset")})
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-10, 315+G_getLS(30,40)+45), "", "mecha_partUp_skillReset.png","mecha_partUp_skillReset.png", clickResetHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=6, childNum=10})

    for mp = 1, 5, 1 do
        local layer = self:getPageLayer(mp)
        self.contentBg:addChild(layer, 2)
        self.pageLayerTb[mp] = layer
    end
    require "luascript/script/componet/pageDialog"
    self.pageTd=pageDialog:new()
    local function onPage(topage)
        self.pageIdx = topage
        self.skillIdx = 1
        self:refreshSkillInfo(topage)
        self:refreshSkillTip(topage)
        self:refreshPageBtnTip(topage)
    end
    self.pageTd:create("panelItemBg.png",CCSizeMake(G_SW,G_SH),CCRect(20, 20, 10, 10),self.contentBg,ccp(0,0),self.layerNum,1,self.pageLayerTb,false,true,onPage,ccp(15,G_SH-410),ccp(G_SW-15,G_SH-410),nil,nil,nil,"mecha_partUp_arrow.png")

    self:refreshSkillInfo(self.pageIdx)
    self:refreshSkillTip(self.pageIdx)
    self:refreshPageBtnTip(self.pageIdx)
end

function mechaPartUpSkillDialog:refreshPageBtnTip(pageIdx)

    local function refreshPageBtnTipHandler(btnItem, number)
        for i=1,2,1 do
            local tmp = pageIdx
            if pageIdx == 1 and number == -1 then
                tmp = 6
            elseif pageIdx == 5 and number == 1 then
                tmp = 0
            end
            local tmpIdx = tmp + i * number
            if tmpIdx == 0 then
                tmpIdx = 5
            elseif tmpIdx == 6 then
                tmpIdx = 1
            end
            if mechaVoApi:checkPartUpCanSelectSkill(self.mechaId, tmpIdx) == true then
                local pos = number > 0 and ccp(15, 0) or ccp(15, 50)
                G_addRedPointSp(btnItem, pos)
                do return end
            else
                G_removeRedPointSp(btnItem)
            end
        end
    end

    if G_isNull(self.pageTd.leftBtn) == false then
        refreshPageBtnTipHandler(self.pageTd.leftBtn, -1)
    end

    if G_isNull(self.pageTd.rightBtn) == false then
        refreshPageBtnTipHandler(self.pageTd.rightBtn, 1)
    end
end

function mechaPartUpSkillDialog:getPageLayer(pageIdx)

    local layer=CCLayer:create()
    layer:setContentSize(CCSizeMake(G_SW,G_SH))
    layer:setAnchorPoint(ccp(0,0))
    layer:setPosition(0,0)
    
    -- G_addSp(layer, ccp(331,G_SH-445), "mecha_partUp_part"..pageIdx.."_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    self:initSkillList(layer,pageIdx)
    self:initBottomContent(layer,pageIdx)

    return layer
end

function mechaPartUpSkillDialog:initSkillList(layer,pageIdx)
    local posY = 315
    local skillListCfg = mechaVoApi:getPartUpAdvanceCfg(self.mechaId,pageIdx,"skill")
    local skillMaxNum = #skillListCfg
    local posXTb = G_getIconSequencePosx(2,102,G_SW/2,skillMaxNum)

    self.skillIdx = 1
    local selectSp = G_addSp(layer, ccp(posXTb[self.skillIdx],posY+G_getLS(30,40)), "mecha_partUp_skillSelect.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=8})

    local function clickSkillHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 10
        if self.skillIdx ~= idx then
            self.skillIdx = idx
            if G_isNull(selectSp) == false then
                selectSp:setPositionX(posXTb[self.skillIdx])
            end
            self:refreshSkillInfo(pageIdx)
        end
    end

    local selectEffSp = G_addSp(layer, ccp(G_SW/2,posY+G_getLS(30,40)+46), "mecha_partUp_skillEffect1.png", {tag=400,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=9})
    G_setBlendFunc(selectEffSp, GL_SRC_ALPHA, GL_ONE)
    selectEffSp:setOpacity(0)

    for i,skillKey in pairs(skillListCfg) do
        local iconSp = G_addSp(layer, ccp(posXTb[i],posY+G_getLS(30,40)), mechaVoApi:getPartUpSkillIconPic(skillKey), {tag=10+i, layerNum=self.layerNum, touchNum=6, callFun=clickSkillHandler, anchorCcp=ccp(0.5,0), childNum=6})
        G_addWrapLb(layer, ccp(posXTb[i],posY+G_getLS(15,20)), mechaVoApi:getPartUpSkillName(skillKey), G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=7, lbType="center", lbTypeV="center"})
        -- 此页是否已解锁
        if mechaVoApi:checkPartUpSkillPageUnlock(self.mechaId,pageIdx) == false then
            iconSp:setColor(ccc3(111,111,111))
            G_addSp(layer, ccp(G_getPx(iconSp), G_getPy(iconSp)+G_getH(iconSp)/2), "mecha_partUp_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=8})
        end
        local flagSp = G_addSp(layer, ccp(G_getPx(iconSp)+23, G_getPy(iconSp)+22), "newUI_checkFlag_2.png", {tag=300+i, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})
        flagSp:setVisible(mechaVoApi:checkPartUpSkillIsActive(self.mechaId,skillKey))
    end

    local tipBgSp = G_addSp(layer, ccp(G_SW/2,posY+G_getLS(30,40)+102), "newUI_label_blackBg.png", {tag=200,noTouch=true, anchorCcp=ccp(0.5,0), childNum=9})
    local tipScaleX = G_SW / G_getW(tipBgSp)
    tipBgSp:setScaleX(tipScaleX)
    local tipLb = G_addWrapLb(tipBgSp, getCenterPoint(tipBgSp), "", G_getLS(22,18), 450, {tag=201,fColor=G_subTitleColor, anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})
    tipLb:setScaleX(1/tipScaleX)
end

function mechaPartUpSkillDialog:initBottomContent(layer,pageIdx)
    local bottomBg = G_addSp_noPlist(layer, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, 0), {tag=100, noTouch=true, anchorCcp=ccp(0.5, 0), childNum=5})
    local bgWidth, bgHeight = G_getW(bottomBg), G_getH(bottomBg)
    G_addScale9Sp(bottomBg, ccp(bgWidth/2,bgHeight-50), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, 190), {anchorCcp=ccp(0.5,1), childNum=0})
    G_addWrapLb(bottomBg, ccp(bgWidth/2,bgHeight-20), getlocal("skill_detail_title"), G_getLS(24,20), 210, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local skillNameLb = G_addLb(bottomBg, ccp(35,bgHeight-60), " ", G_getLS(22,18), {tag=101, fColor=G_newGoldColor, anchorCcp=ccp(0,1), childNum=1})
    skillNameLb:setVisible(false)
    local skillStatusLb = G_addLb(bottomBg, ccp(G_getPx(skillNameLb)+G_getW(skillNameLb)+10,G_getPy(skillNameLb)-G_getH(skillNameLb)/2), getlocal("mecha_partUp_isActive"), G_getLS(20,16), {tag=102, fColor=G_ColorEquipGreen, anchorCcp=ccp(0,0.5), childNum=1})
    skillStatusLb:setVisible(false)
    local skillIconSp = G_addSp(bottomBg, ccp(G_getPx(skillNameLb), G_getPy(skillNameLb)-G_getH(skillNameLb)-15), mechaVoApi:getPartUpSkillIconPic(self:getCurSkillKey(pageIdx)), {tag=103, noTouch=true, anchorCcp=ccp(0,1), childNum=1})
    skillIconSp:setVisible(false)
    local descPosX = G_getPx(skillIconSp)+G_getW(skillIconSp)+20
    local skillDescLb = G_addWrapLb(bottomBg, ccp(descPosX,G_getPy(skillIconSp)), " ", G_getLS(20,16), bgWidth-20-descPosX, {tag=104, anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    skillDescLb:setVisible(false)

    local tvW = bgWidth-20-descPosX
    local function tvCallBack(handler,fn,idx,cel)
        local lbH = G_getH(skillDescLb)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local pageIdx = self.pageIdx or 1
            local skillKey = self:getCurSkillKey(pageIdx)
            local skillStr = mechaVoApi:getPartUpSkillDesc(skillKey)
            skillDescLb:setString(skillStr)
            lbH = G_getH(skillDescLb)
            return CCSizeMake(tvW,lbH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local pageIdx = self.pageIdx or 1
            local skillKey = self:getCurSkillKey(pageIdx)
            local skillStr = mechaVoApi:getPartUpSkillDesc(skillKey)
            G_addWrapLb(cell, ccp(0,lbH), skillStr, G_getLS(20,16), tvW, {tag=104, anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvW,120),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tableView:setPosition(descPosX,100)
    tableView:setMaxDisToBottomOrTop(50)
    bottomBg:addChild(tableView,3)
    self["tv"..pageIdx] = tableView

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if mechaVoApi:getMechaStatus(self.mechaId) == 3 then
            G_showTipsDialog(getlocal("backstage37024"))
            do return end
        end

        local flag, status, needNum = mechaVoApi:checkPartUpCanSelectSkill(self.mechaId,pageIdx)
        if flag == false then
            G_showTipsDialog(getlocal("mecha_partUp_selectSkillTip"..(1+status),{needNum}))
            do return end
        end

        local function requestCallBack()
            self.operateFlag = true
            self:refreshSkillInfo(pageIdx)
            self:refreshSkillCheckFlag(pageIdx)
            self:refreshSkillTip(pageIdx)
            self:showSkillSelectEffect(pageIdx)
        end
        mechaVoApi:requestPartSkillSelect(requestCallBack,self.mechaId,pageIdx,self:getCurSkillKey(pageIdx))
    end
    self.skillBtnTb[pageIdx] = G_addBtn(bottomBg, self.layerNum, ccp(bgWidth/2, 35), getlocal("mecha_cpu_planBtn1"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {lbTag=37, fsize=G_getLS(20,16),textWidth=150, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=1})
    self.skillBtnTb[pageIdx]:setVisible(false)

    self:refreshSkillInfo()
end

function mechaPartUpSkillDialog:getCurSkillKey(pageIdx)
    local skillListCfg = mechaVoApi:getPartUpAdvanceCfg(self.mechaId,pageIdx,"skill")
    return skillListCfg[self.skillIdx]
end

function mechaPartUpSkillDialog:refreshSkillTip(pageIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    local curLayer = self.pageLayerTb[pageIdx]
    if G_isNull(curLayer) == true then
        do return end
    end
    local tipBgSp = tolua.cast(curLayer:getChildByTag(200),"CCSprite")
    if tipBgSp then
        local tipLb = tolua.cast(tipBgSp:getChildByTag(201),"CCLabelTTF")
        if tipLb then
            local flag, status, needNum = mechaVoApi:checkPartUpCanSelectSkill(self.mechaId,self.pageIdx)
            tipLb:setString(getlocal("mecha_partUp_selectSkillTip"..(1+status),{needNum}))
        end
    end
end

function mechaPartUpSkillDialog:refreshSkillCheckFlag(pageIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    local curLayer = self.pageLayerTb[pageIdx]
    if G_isNull(curLayer) == true then
        do return end
    end
    local skillListCfg = mechaVoApi:getPartUpAdvanceCfg(self.mechaId,pageIdx,"skill")
    for i,skillKey in pairs(skillListCfg) do
        local flagSp = tolua.cast(curLayer:getChildByTag(300+i),"CCSprite")
        if flagSp then
            if mechaVoApi:checkPartUpSkillIsActive(self.mechaId,skillKey) == true then
                flagSp:setVisible(true)
            else
                flagSp:setVisible(false)
            end
        end
    end
end

function mechaPartUpSkillDialog:showSkillSelectEffect(pageIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    local curLayer = self.pageLayerTb[pageIdx]
    if G_isNull(curLayer) == true then
        do return end
    end
    local effSp = tolua.cast(curLayer:getChildByTag(400),"CCSprite")
    if effSp then
        effSp:stopAllActions()
        local skillIconSp = tolua.cast(curLayer:getChildByTag(10+self.skillIdx),"CCSprite")
        effSp:setPositionX(G_getPx(skillIconSp))
        local anim = G_getImageSequenceAnimate("mecha_partUp_skillEffect",1,7,0.1,false)
        local fadeIn = CCFadeIn:create(0.01)
        local fadeOut = CCFadeOut:create(0.01)
        local seq = G_getActionSequence({fadeIn,anim,fadeOut})
        effSp:runAction(seq)
    end
end

function mechaPartUpSkillDialog:refreshSkillInfo(pageIdx)
    if self:checkCanRefresh() == false then
        do return end
    end
    local curLayer = self.pageLayerTb[pageIdx]
    if G_isNull(curLayer) == true then
        do return end
    end
    local curBottomBg = tolua.cast(curLayer:getChildByTag(100),"CCSprite")
    if curBottomBg == nil then
        do return end
    end
    local skillKey = self:getCurSkillKey(pageIdx)
    local skillNameLb = tolua.cast(curBottomBg:getChildByTag(101),"CCLabelTTF")
    if skillNameLb then
        skillNameLb:setString(mechaVoApi:getPartUpSkillName(skillKey))
        skillNameLb:setVisible(true)
    end
    local skillStatusLb = tolua.cast(curBottomBg:getChildByTag(102),"CCLabelTTF")
    if skillStatusLb then
        if skillNameLb then
            skillStatusLb:setPositionX(G_getPx(skillNameLb)+G_getW(skillNameLb)+10)
        end
        if mechaVoApi:checkPartUpSkillIsActive(self.mechaId,skillKey) == true then
            skillStatusLb:setVisible(true)
        else
            skillStatusLb:setVisible(false)
        end
    end
    local skillIconSp = tolua.cast(curBottomBg:getChildByTag(103),"CCSprite")
    if skillIconSp then
        G_changeSprite(skillIconSp, mechaVoApi:getPartUpSkillIconPic(skillKey))
        skillIconSp:setVisible(true)
    end
    self.pageIdx = pageIdx
    if self["tv"..pageIdx] then
        self["tv"..pageIdx]:reloadData()
    end
    local btnItem = self.skillBtnTb[pageIdx]
    if G_isNull(btnItem) == false then
        -- local btnLb = tolua.cast(btnItem:getChildByTag(37),"CCLabelTTF")
        if mechaVoApi:checkPartUpCanSelectSkill(self.mechaId,pageIdx) == true then
            -- btnLb:setString(getlocal("choosed"))
            btnItem:setEnabled(true)
            btnItem:setVisible(true)
        else
            -- btnLb:setString(getlocal("mecha_cpu_planBtn1"))
            btnItem:setEnabled(false)
            btnItem:setVisible(false)
        end
    end
end

function mechaPartUpSkillDialog:initTableView()
    
end