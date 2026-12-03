
-- 船坞改造厂 主界面
dockRefitMainDialog=commonDialog:new()

function dockRefitMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.curGunPos = nil -- 当前选择的炮口位置
    nc.weaponBgSpTb = {}
    nc.weaponKeyTb = {}
    nc.selectPos = nil
    nc.selectPosSp = nil

    G_ap("public/dockRefit/dockRefitImage1")
    G_ap("public/dockRefit/dockRefitImage2")
    return nc
end

function dockRefitMainDialog:dispose()
    eventDispatcher:removeEventListener("dockRefit.main.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/dockRefit/dockRefitImage1")
    G_rp("public/dockRefit/dockRefitImage2")
    G_rj("public/dockRefit/dockRefit_bkg1.jpg")

    -- if tankWarehouseScene then
    --     tankWarehouseScene:setShow()
    -- end
end

function dockRefitMainDialog:resetTab()

    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()
    
    if tankWarehouseScene then
        tankWarehouseScene:setHide()
    end
end

function dockRefitMainDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/dockRefit/dockRefit_bkg1.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    local paramTb = {}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 7, "dockRefit_mainInfo",{touchNum=8,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    self:initAllAtt()

    self.selectPosSp = G_addSp(self.contentBg, ccp(-9999,-9999), "dockRefit_selectBorder.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, scale=1})
    self.selectPosSp:setVisible(false)

    local function clickPosBgHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local pos = tag - 100
        print("pos === ",pos)
        if dockRefitVoApi:checkWeaponPosEquiped(pos) == false then
            local sp = self.weaponBgSpTb[pos]
            if G_isNull(sp) == false and G_isNull(self.selectPosSp) == false then
                if self.selectPos == pos then
                    self.selectPos = nil
                    self.selectPosSp:setVisible(false)
                    self.selectPosSp:setPosition(ccp(-9999,-9999))
                else
                    self.selectPos = pos
                    self.selectPosSp:setPosition(sp:getPosition())
                    self.selectPosSp:setVisible(true)
                end
            end
        end
    end
    local gunPosTb = {ccp(120,G_SH-520),ccp(255,G_SH-470),ccp(390,G_SH-420),ccp(525,G_SH-370)}
    for k,v in pairs(gunPosTb) do
        local sp = G_addSp(self.contentBg, ccp(v.x,v.y+G_is5x(0, 20)), "dockRefit_weaponPosBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addSp(sp, ccp(G_getW(sp)/2,G_getH(sp)/2-5), "newUI_plusBtn1.png", {scale=0.55, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        local touchSp = G_addScale9Sp(sp, getCenterPoint(sp), "newUI_bkg.png", CCRect(20, 20, 2, 2), CCSizeMake(G_getW(sp),G_getH(sp)), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clickPosBgHandler, childNum=1, touchNum=7, tag=100+k})
        touchSp:setVisible(false)

        G_addWrapLb(sp, ccp(G_getW(sp)/2, G_getH(sp)-12), getlocal("dockRefit_gunPos_"..k), G_getLS(19,15), 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1,tag=37})
        self.weaponBgSpTb[k] = sp

        self:initWeaponEquipSp(k)
    end

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print(tag)
        if tag == 11 then
            dockRefitVoApi:showBookDialog(self.layerNum+1)
        elseif tag == 12 then
            dockRefitVoApi:showShopDialog(self.layerNum+1)
        elseif tag == 13 then
            dockRefitVoApi:showStoreSD(self.layerNum+1,self)
        elseif tag == 14 then
            blueCaveVoApi:showMainDialog(self.layerNum+1)
        end
    end
    self.bookBtnItem = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-G_getLS(270,300), 400), getlocal("dockRefit_funcBtn1"), "dockRefit_btn_book.png","dockRefit_btn_book.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8})
    self.shopBtnItem = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-G_getLS(170,185), 400), getlocal("dockRefit_funcBtn2"), "dockRefit_btn_shop.png","dockRefit_btn_shop.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-70, 400), getlocal("dockRefit_funcBtn3"), "dockRefit_btn_store.png","dockRefit_btn_store.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=13, anchorCcp=ccp(0.5,0.5), touchNum=8})
    G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-70, 520), getlocal("dockRefit_funcBtn4"), "dockRefit_btn_cave.png","dockRefit_btn_cave.png", clickHandler, {textWidth=120, textPosType=1, useBtn6=true, tag=14, anchorCcp=ccp(0.5,0.5), touchNum=8})

    local tvBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2,10), "dockRefit_borderBg1.png", CCRect(142, 42, 2, 2), CCSizeMake(G_SW-20,300), {anchorCcp=ccp(0.5,0), childNum=3})

    self.cellWidth = G_getW(tvBgSp) - 40
    self.cellHeight = 120
    self.dataList = dockRefitVoApi:getSortWeaponList()
    self.rowNum = 4
    self.tvNum = math.ceil(#self.dataList/self.rowNum)
    self.cellPosXTb = G_getIconSequencePosx(2,145,G_getW(tvBgSp)/2,self.rowNum)
    -- print("dataList  num == ",self.tvNum)
    -- G_dayin(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getH(tvBgSp)-25),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,13)
    tvBgSp:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(tvBgSp, ccp(G_getW(tvBgSp)/2, G_getH(tvBgSp)/2), getlocal("dockRefit_bagNoWeapon"), G_t4, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_getW(tvBgSp)/2,G_getH(tvBgSp))
    topForbidSp:setVisible(false)
    tvBgSp:addChild(topForbidSp)

    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            if data.oType == "equip" then
                self:refreshEquipWeapon()
            elseif data.oType == "list" then
                self:refreshTv()
            else
                self:refreshEquipWeapon(true)
                self:refreshTv()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("dockRefit.main.refresh",refreshListener)
end

function dockRefitMainDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for k = 1, self.rowNum, 1 do
            local cellIdx = idx*self.rowNum + k
            local cellData = self.dataList[cellIdx]
            if cellData then
                local weaponSp = dockRefitVoApi:getWeaponIcon(cellData.key,{wData=cellData, parent=self, layerNum=self.layerNum, showType=2, touchNum=3})
                weaponSp:setPosition(self.cellPosXTb[k],self.cellHeight/2)
                cell:addChild(weaponSp)

                if dockRefitVoApi:checkWeaponIsEquiped(cellData.key) == true then
                    G_addSp(weaponSp, ccp(G_getW(weaponSp),G_getH(weaponSp)), "dockRefit_equipFlag.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})
                end

                if cellData.waitCompose == true then
                    local function composeHandler()
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function requestCallBack()
                            G_showTipsDialog(getlocal("alliance_successfulOperation"))
                            self:refreshTv()
                        end
                        local function confirm()
                            dockRefitVoApi:requestWeaponCompose(requestCallBack,dockRefitVoApi:getFragmentKey(cellData.key))
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("dockRefit_composePrompt",{getlocal("dockRefit_weaponName_"..cellData.key)}),nil,self.layerNum+1)
                    end
                    local touchSp = G_addScale9Sp(weaponSp, getCenterPoint(weaponSp), "newUI_bkg.png", CCRect(20, 20, 2, 2), CCSizeMake(G_getW(weaponSp),G_getH(weaponSp)), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=composeHandler, childNum=20, touchNum=4})
                    touchSp:setOpacity(0)
                    local blackBgSp = G_addScale9Sp(touchSp, getCenterPoint(touchSp), "BlackAlphaBg.png", CCRect(20, 20, 2, 2), CCSizeMake(G_getW(touchSp),40), {anchorCcp=ccp(0.5,0.5), childNum=1})
                    G_addWrapLb(blackBgSp, getCenterPoint(blackBgSp), getlocal("alienWeapon_list_composeTip"), G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})
                end
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function dockRefitMainDialog:refreshTv(recordPos)
    if self and self:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            self.dataList = dockRefitVoApi:getSortWeaponList()
            self.tvNum = math.ceil(#self.dataList/self.rowNum)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        if G_isNull(self.coinNumLb) == false then
            self.coinNumLb:setString(FormatNumber(kingBattleVoApi:getBetCoinNum(1)))
        end
        G_cancleLoginLoading()
    end
end

function dockRefitMainDialog:initWeaponEquipSp(idx)
    local sp = self.weaponBgSpTb[idx]
    if G_isNull(sp) == true then
        do return end
    end
    local oldWeaponBgSp = tolua.cast(sp:getChildByTag(11),"CCSprite")
    if oldWeaponBgSp ~= nil then
        oldWeaponBgSp:removeFromParentAndCleanup(true)
        oldWeaponBgSp = nil
    end
    local lb = tolua.cast(sp:getChildByTag(37),"CCLabelTTF")
    if lb then
        lb:setVisible(true)
    end
    local equipWeaponKey = dockRefitVoApi:getWeaponEquipList(idx)
    if equipWeaponKey ~= nil then
        self.weaponKeyTb[idx] = equipWeaponKey
        if equipWeaponKey ~= 0 then
            local weaponIconSp = dockRefitVoApi:getWeaponIcon(equipWeaponKey,{layerNum=self.layerNum, equipPos=idx, touchNum=8, showType=2})
            weaponIconSp:setPosition(getCenterPoint(sp))
            weaponIconSp:setTag(11)
            sp:addChild(weaponIconSp,2)
            if self.selectPos == idx then
                self.selectPos = nil
                if G_isNull(self.selectPosSp) == false then
                    self.selectPosSp:setVisible(false)
                    self.selectPosSp:setPosition(ccp(-9999,-9999))
                end
            end
            if lb then
                lb:setVisible(false)
            end
        end
    end
end

function dockRefitMainDialog:refreshEquipWeapon(flag)
    if self and self:checkCanRefresh() == true then
        G_showLoginLoading()
        for k, v in pairs(self.weaponBgSpTb) do
            if G_checkIsSameString(self.weaponKeyTb[k], dockRefitVoApi:getWeaponEquipList(k)) == false or flag == true then
                self:initWeaponEquipSp(k)
            end
        end
        self:initAllAtt()
        G_cancleLoginLoading()
    end
end

function dockRefitMainDialog:initAllAtt()

    if G_isNull(self.attLayer) == false then
        self.attLayer:removeFromParentAndCleanup(true)
        self.attLayer = nil
    end

    local allAtt = dockRefitVoApi:getAllAtt(true)
    local allAttTb = superEquipVoApi:getEquipAttUpForShow(allAtt)
    local attNum = #allAttTb
    local bgWidth, bgHeight = G_getLS(280,400), G_getLS(110,100)+31*math.ceil(attNum/2)

    self.attLayer = CCLayer:create()
    self.attLayer:setContentSize(CCSizeMake(bgWidth, bgHeight))
    self.attLayer:setPosition(ccp(10, G_SH-90-bgHeight))
    self.contentBg:addChild(self.attLayer)

    local attBgSp = G_addScale9Sp(self.attLayer, ccp(0,0), "dockRefit_borderBg2.png", CCRect(19, 19, 2, 2), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0,0), childNum=3})

    local powerLb = G_addWrapLb(attBgSp, ccp(bgWidth/2,bgHeight-15), getlocal("reactor_power",{math.floor(dockRefitVoApi:getTotalPower())}), G_getLS(20,16), bgWidth-10, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    if attNum > 0 then
        for k, v in pairs(allAttTb) do
            local x = k%2 == 1 and 10 or bgWidth/2+10
            local y = G_getPy(powerLb) - G_getH(powerLb) - 10 - math.floor((k-1)/2)*30
            local attNameLb = G_addLb(attBgSp, ccp(x,y), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=1})
            local attValueLb = G_addLb(attBgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb)+G_getLS(10,15),G_getPy(attNameLb)-G_getH(attNameLb)/2), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})
        end
    else
        G_addWrapLb(attBgSp, ccp(G_getW(attBgSp)/2, (bgHeight-30)/2), getlocal("championshipWar_no_buff"), G_getLS(20,16), bgWidth-30,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1})
    end

    local equipList = dockRefitVoApi:getWeaponEquipList()
    if equipList then
        local num = #equipList
        local posXTb = G_getIconSequencePosx(1, 70, 15, num)
        local posIdx = 1
        for k, v in pairs(equipList) do
            if v ~= 0 then
                local wData = dockRefitVoApi:getWeaponList(v)
                if wData then
                    local sp = dockRefitVoApi:getGroupSkillIcon(wData)
                    if sp then
                        sp:setAnchorPoint(ccp(0,0.5))
                        sp:setPosition(posXTb[posIdx], 35)
                        posIdx = posIdx + 1
                        sp:setScale(55/G_getH(sp))
                        attBgSp:addChild(sp)

                        local function clickSkillIcon()
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            dockRefitVoApi:showWeaponGroupSkillDetailSD(self.layerNum+1,self,v)
                        end
                        local touchSp = G_addSp(sp, getCenterPoint(sp), dockRefitVoApi:getWeaponGroupSkillPic(dockRefitVoApi:getWeaponActiveGroupSkillKey(wData.key,wData)), {layerNum=self.layerNum, touchNum=8, callFun=clickSkillIcon, anchorCcp=ccp(0.5, 0.5), childNum=1})
                        touchSp:setVisible(false)
                    end
                end
            end
        end
    end
end

function dockRefitMainDialog:initTableView()
    
end

function dockRefitMainDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if G_isNull(self.bookBtnItem) == false then
        if dockRefitVoApi:checkBookCanReward() == true then
            G_addRedPointSp(self.bookBtnItem,ccp(58,62))
        else
            G_removeRedPointSp(self.bookBtnItem)
        end
    end
    if G_isNull(self.shopBtnItem) == false then
        if dockRefitVoApi:checkLotteryCanFreeAndReward() == true then
            G_addRedPointSp(self.shopBtnItem,ccp(58,62))
        else
            G_removeRedPointSp(self.shopBtnItem)
        end
    end
end