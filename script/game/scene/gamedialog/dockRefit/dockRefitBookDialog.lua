
-- 船坞改造厂 武器图鉴
dockRefitBookDialog=commonDialog:new()

function dockRefitBookDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function dockRefitBookDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rj("public/dockRefit/dockRefit_bkg3.jpg")
end

function dockRefitBookDialog:resetTab()

    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()

    -- if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 178 then
    --     otherGuideMgr:toNextStep()
    -- end

    -- base.pauseSync = true
end

function dockRefitBookDialog:initTableView()
    
end

function dockRefitBookDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/dockRefit/dockRefit_bkg3.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    local paramTb = {}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-110), 3, "dockRefit_bookInfo",{touchNum=7,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local starSp = G_addSp(self.contentBg, ccp(G_SW/2,G_SH-110), "dockRefit_star.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.65})
    G_addWrapLb(self.contentBg, ccp(G_getPx(starSp)-G_getW(starSp)/2-10,G_getPy(starSp)), getlocal("dockRefit_bookSumStar"), 20, 250, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
    self.starNumLb = G_addLb(self.contentBg, ccp(G_getPx(starSp)+G_getW(starSp)/2+10,G_getPy(starSp)), dockRefitVoApi:getBookStarNum(), 20, {anchorCcp=ccp(0,0.5), childNum=1})

    self:initStarAddAtt()

    local tvPosY = G_SH-150-270-20
    local tvBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2,tvPosY), "dockRefit_borderBg1.png", CCRect(142, 42, 2, 2), CCSizeMake(G_SW-20,tvPosY-15), {anchorCcp=ccp(0.5,1), childNum=3})

    self.cellWidth = G_getW(tvBgSp)
    self.cellHeight = 120
    self.wKeyList = self:getSortWeaponList()
    self.rowNum = 4
    self.tvNum = math.ceil(#self.wKeyList/self.rowNum)
    self.cellPosXTb = G_getIconSequencePosx(2,145,G_getW(tvBgSp)/2,self.rowNum)
    -- print("dataList  num == ",self.tvNum)
    -- G_dayin(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getH(tvBgSp)-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,8)
    tvBgSp:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_getW(tvBgSp)/2,G_getH(tvBgSp))
    topForbidSp:setVisible(false)
    tvBgSp:addChild(topForbidSp)
end

function dockRefitBookDialog:initStarAddAtt()
    if G_isNull(self.contentBg) == true then
        do return end
    end
    local attBgSp = tolua.cast(self.contentBg:getChildByTag(101),"CCSprite")
    if attBgSp ~= nil then
        attBgSp:removeFromParentAndCleanup(true)
        attBgSp = nil
    end
    attBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2,G_SH-150), "dockRefit_borderBg2.png", CCRect(19, 19, 2, 2), CCSizeMake(G_SW-20,270), {anchorCcp=ccp(0.5,1), childNum=3, tag=101, touchNum=2})  
    G_addWrapLb(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)-25), getlocal("allianceDomain_main_add"), G_getLS(24,22), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})
    local attMap = dockRefitVoApi:getBookAddAtt()
    local attTb = superEquipVoApi:getEquipAttUpForShow(attMap)
    if #attTb > 0 then
        for k, v in pairs(attTb) do
            local x,y = k%2==1 and 50 or G_getW(attBgSp)/2+50, G_getH(attBgSp)-50-math.floor((k-1)/2)*35
            local attNameLb = G_addWrapLb(attBgSp, ccp(x,y), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), 120, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
            local attValueLb = G_addWrapLb(attBgSp, ccp(G_getPx(attNameLb)+G_getW(attNameLb),G_getPy(attNameLb)-G_getH(attNameLb)/2), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        end
    else
        G_addWrapLb(attBgSp, ccp(G_getW(attBgSp)/2,(G_getH(attBgSp)-30)/2), getlocal("tactical_pos_addAtt_no"), G_getLS(22,20), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

    local function clickLockHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        dockRefitVoApi:showBookStarAttSD(self.layerNum+1,self)
    end
    local unlockSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)-25,G_getH(attBgSp)-25), "dockRefit_bookBuffIcon.png", {callFun=clickLockHandler, layerNum=self.layerNum, touchNum=7, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7})
    G_addWrapLb(attBgSp, ccp(G_getPx(unlockSp)-G_getW(unlockSp)/2+3,G_getPy(unlockSp)), getlocal("dockRefit_bookStarUnlock"), G_getLS(20,16), 120, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})
end

function dockRefitBookDialog:getSortWeaponList()
    local bRet = {}
    local cfg = dockRefitVoApi:getCfg("weaponList")
    for k,v in pairs(cfg) do
        if v.isShow == 1 then
            table.insert(bRet, k)
        end
    end
    local function sortHandler(a,b)
        local aid = tonumber(RemoveFirstChar(a))
        local bid = tonumber(RemoveFirstChar(b))
        if aid and bid then
            return aid < bid
        end
        return false
    end
    table.sort(bRet,sortHandler)
    return bRet
end

function dockRefitBookDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for k = 1, self.rowNum, 1 do
            local cellIdx = idx*self.rowNum + k
            local wKey = self.wKeyList[cellIdx]
            if wKey then

                local isOwn = dockRefitVoApi:getWeaponList(wKey) ~= nil

                local weaponSp = dockRefitVoApi:getWeaponIcon(wKey,{showType=1,layerNum=self.layerNum, touchNum=3,parent=self,noBullet=isOwn==false,noLevel=isOwn==false})
                weaponSp:setPosition(self.cellPosXTb[k],self.cellHeight/2)
                cell:addChild(weaponSp)

                if isOwn == false then
                    local blackBgSp = G_addScale9Sp(weaponSp, getCenterPoint(weaponSp), "BlackAlphaBg.png", CCRect(20, 20, 2, 2), CCSizeMake(G_getW(weaponSp),G_getH(weaponSp)), {anchorCcp=ccp(0.5,0.5), childNum=1})
                    G_addWrapLb(blackBgSp, getCenterPoint(blackBgSp), getlocal("ac_hhjj_lb12"), G_getLS(22,18), G_getW(weaponSp)-5, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorRedFlower})
                end

                local unlockRwd,unlockFlag = dockRefitVoApi:getBookUnlockRwdGems(wKey)
                -- print("unlockRwd,unlockFlag == ",unlockRwd,unlockFlag)
                if unlockRwd > 0 then
                    local function clickRewardHandler()
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function requestCallBack()
                            G_showTipsDialog(getlocal("receivereward_received_success"))
                            local tmp = {u={{gems=unlockRwd,index=1}}}
                            FormatItem2(tmp,false,true)
                            playerVoApi:setGems(playerVoApi:getGems() + unlockRwd)
                            self:refreshTv(true)
                        end
                        dockRefitVoApi:requestBookReward(requestCallBack,wKey,unlockFlag == 0 and 1 or 2)
                    end
                    local touchSp = G_addScale9Sp(weaponSp, getCenterPoint(weaponSp), "newUI_bkg.png", CCRect(20, 20, 2, 2), CCSizeMake(G_getW(weaponSp),G_getH(weaponSp)), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clickRewardHandler, childNum=4, touchNum=3})
                    touchSp:setOpacity(0)
                    local gemsSp = G_addSp(touchSp, ccp(G_getW(touchSp)-15,G_getH(touchSp)-5), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=1,scale=1.5})

                    G_addOneEff(touchSp, ccp(G_getPx(gemsSp), G_getPy(gemsSp)+2), 10, "dockRefit_gemEff_", {startIdx=1, delay=0.1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scaleX=0.67, scaleY=0.78, childNum=2})

                    local blackBgSp = G_addSp(touchSp, ccp(G_getW(touchSp)-15,G_getH(touchSp)-20), "newUI_label_blackBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
                    blackBgSp:setScaleX(0.6)
                    blackBgSp:setScaleY(0.75)
                    G_addWrapLb(touchSp, ccp(G_getPx(blackBgSp),G_getPy(blackBgSp)), "+"..unlockRwd, 16, 50, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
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

function dockRefitBookDialog:refreshTv(recordPos)
    if self:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        if G_isNull(self.starNumLb) == false then
            self.starNumLb:setString(dockRefitVoApi:getBookStarNum())
        end
        G_cancleLoginLoading()
    end
end