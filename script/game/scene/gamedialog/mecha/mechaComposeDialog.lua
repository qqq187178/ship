
-- 灭世机甲 组装机甲 解锁机甲
mechaComposeDialog=commonDialog:new()

function mechaComposeDialog:new(mechaId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId
    nc.operateFlag = false

    G_ap("public/mecha/mechaImage")
    G_ap("public/mecha/mechaImage_part")
    G_ap("public/mecha/mechaImage_part_"..mechaId)
    return nc
end

function mechaComposeDialog:dispose()

    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("mecha.main.refresh",{oType="compose"})
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rp("public/mecha/mechaImage_part_"..self.mechaId)

    self = nil

    G_rp("public/mecha/mechaImage")
    G_rp("public/mecha/mechaImage_part")
    G_rj("public/mecha/mecha_main_bkg.jpg")
end

function mechaComposeDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 180 then
        otherGuideMgr:toNextStep()
    end
end

function mechaComposeDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_main_bkg.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    local paramTb = {nil,{mechaVoApi:getCfg("levelUnlock")},{mechaVoApi:getCfg("fightUnlock")}}
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "mecha_compose_info", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    local btnMenu=CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(0,0)
    self.contentBg:addChild(btnMenu, 2)

    local GH=1136
    local posTb = {
        m1 = {ccp(333.5,G_SH-477.5), ccp(333.5, G_SH-557.5), ccp(339.5, G_SH-514.5), ccp(320.5, G_SH-679.5), ccp(325.5, G_SH-771.5)},
        m2 = {ccp(328, G_SH-451), ccp(332.5, G_SH-560.5), ccp(331.5, G_SH-492.5), ccp(307.5, G_SH-626.5), ccp(319, G_SH-760)},
        m3 = {ccp(323,G_SH-386.5), ccp(322.5, G_SH-523), ccp(319.5, G_SH-377), ccp(310, G_SH-601.5), ccp(320, G_SH-747)},
        m4 = {ccp(297,G_SH-435), ccp(349, G_SH-473), ccp(303, G_SH-485), ccp(259, G_SH-700), ccp(287, G_SH-737)},
        m5 = {ccp(285+30,G_SH-GH+721.5-160), ccp(319+30, G_SH-GH+665-160), ccp(323+30, G_SH-GH+721.5-160), ccp(325.5+30, G_SH-GH+721-160), ccp(309.5+30, G_SH-GH+581-160)},
        m6 = {ccp(355.5,G_SH-GH+821-80), ccp(364, G_SH-GH+582-80), ccp(366.5, G_SH-GH+681-80), ccp(136.5, G_SH-GH+483-80), ccp(362.5, G_SH-GH+480.5-80)},
    }
    
    self.partSpTb = {}
    local mechaMakeCfg = mechaVoApi:getCfg("mechaMakeList")[self.mechaId]

    local function clickPartHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local mp = tag - 10
        for k,v in pairs(self.partSpTb) do
            if mechaVoApi:checkPartUnlock(self.mechaId, k) == false then
                if G_isNull(v) == false then
                    self:showSelectAction(v, k == mp)
                end
            end
        end
        local function operateCallBack()
            if self:checkCanRefresh() == false then
                do return end
            end
            self.operateFlag = true
            local sp = self.partSpTb[mp]
            if G_isNull(sp) == false then
                self:refreshFadeAction()
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_part_"..self.mechaId.."_"..mp..".png")
                sp:setDisplayFrame(frame)
            end
        end
        local function closeCallBack()
            if self:checkCanRefresh() == false then
                do return end
            end
            for k,v in pairs(self.partSpTb) do
                if mechaVoApi:checkPartUnlock(self.mechaId, k) == false then
                    if G_isNull(v) == false then
                        self:showSelectAction(v, false)
                    end
                end
            end
        end
        mechaVoApi:showPartComposeSD(self.layerNum+1,self,self.mechaId,mp,operateCallBack,closeCallBack)
    end

    local mechaNode = CCNode:create()
    mechaNode:setContentSize(CCSizeMake(G_SW,G_SH))
    mechaNode:setAnchorPoint(ccp(0.5,0.5))
    mechaNode:setPosition(G_SW/2,G_SH/2)
    mechaNode:setScale(1.15)
    self.contentBg:addChild(mechaNode)

    local childNumCfg = {3,2,5,4,1}
    if self.mechaId=="m5" then
        childNumCfg = {5,4,3,2,1}
    end
    local touchNum = {
        m1 = {8, 7, 6, 4, 5},
        m2 = {8, 7, 6, 4, 5},
        m3 = {8, 7, 6, 4, 5},
        m4 = {7, 6, 8, 4, 5},
        m5 = {8, 7, 5, 4, 6},
        m6 = {8, 7, 6, 5, 9},
    }

    for k,v in pairs(mechaMakeCfg) do
        local pos = posTb[self.mechaId][v.mp]
        local unlock = mechaVoApi:checkPartUnlock(self.mechaId, v.mp)
        local pic = unlock == true and "mecha_part_"..self.mechaId.."_"..v.mp..".png" or "mecha_partBlue_"..self.mechaId.."_"..v.mp..".png"
        local childNum = 6 - v.mp
        if self.mechaId == "m4" then
            childNum = childNumCfg[v.mp]
        end
        local partSp = G_addSp(mechaNode, ccp(pos.x, pos.y+100), pic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=childNum})
        if unlock == false then
            partSp:setColor(ccc3(151,151,151))
        end
        local partSize = CCSizeMake(G_getW(partSp),G_getH(partSp))
        local touAnchor = ccp(0.5,0)
        local touchPos = ccp(G_getW(partSp)/2,0)

        if v.mp == 1 then
            if self.mechaId == "m4" then
                partSize = CCSizeMake(partSize.width*1.5, partSize.height+50)
            else
                partSize = CCSizeMake(partSize.width*2, partSize.height+50)
            end
        elseif v.mp == 2 then
            if self.mechaId=="m5" then
                partSize = CCSizeMake(partSize.width-100, partSize.height)
                touchPos.x = 80
            elseif self.mechaId=="m6" then
                -- touchPos = ccp(touchPos.x+100, touchPos.y)
                partSize = CCSizeMake(200, 100)
                touchPos.x = 250
                touchPos.y = 260
            else
                partSize.height = partSize.height-55
                touchPos.y = 55
            end
        elseif v.mp == 3 then
            if self.mechaId == "m4" then
                partSize = CCSizeMake(82, 92)
                touAnchor = ccp(0.5, 0.5)
                touchPos = ccp(45, 50)
            elseif self.mechaId == "m5" then
                partSize = CCSizeMake(partSize.width, 120)
                touAnchor = ccp(0.5, 0.5)
                touchPos.y = 150
            end
        elseif v.mp == 4 then
            if self.mechaId == "m5" then
                partSize = CCSizeMake(partSize.width, 80)
                touAnchor = ccp(0.5, 0.5)
                touchPos.y = 30
            elseif self.mechaId == "m6" then
                partSize.width = partSize.width-80
            end
        elseif v.mp == 5 then
            if self.mechaId == "m4" then
                partSize.width = partSize.width - 50
            else
                partSize.width = partSize.width - 60
            end
            touchPos.x = touchPos.x+5
            touchPos.y = touchPos.y-15
        end
        
        local touchSp = G_addScale9Sp(partSp, touchPos, "newUI_bkg3.png", CCRect(14, 14, 1, 1), partSize, {scale=0.85, tag=(10+v.mp), callFun=clickPartHandler, anchorCcp=touAnchor, childNum=1, layerNum=self.layerNum, touchNum=touchNum[self.mechaId][v.mp]})
        touchSp:setVisible(false)
        
        if self.mechaId == "m4" and v.mp == 3 then
            local touchSp2 = G_addScale9Sp(partSp, ccp(282-41,46), "newUI_bkg3.png", CCRect(14, 14, 1, 1), partSize, {scale=0.85, tag=(10+v.mp), callFun=clickPartHandler, anchorCcp=touAnchor, childNum=1, layerNum=self.layerNum, touchNum=touchNum[self.mechaId][v.mp]})
            touchSp2:setVisible(false)
        end

        self.partSpTb[v.mp] = partSp
    end

    self:refreshFadeAction()

    G_addWrapLb(self.contentBg, ccp(G_SW/2,G_SH-850), getlocal("mecha_compose_prompt1"), G_t4, 400, {fColor=G_weakWarningColor, anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
end

function mechaComposeDialog:showSelectAction(sp, flag)
    if flag == true then
        sp:setColor(ccc3(255,255,255))
    else
        sp:setColor(ccc3(151,151,151))
    end
end

function mechaComposeDialog:getPartPos(mp)
    local x,y = self.partSpTb[mp]:getPositionX(),self.partSpTb[mp]:getPositionY()
    return x,y
end

function mechaComposeDialog:refreshFadeAction()
    local flag = true
    for k,v in pairs(self.partSpTb) do
        v:stopAllActions()
        v:setOpacity(255)
        if flag and mechaVoApi:checkPartUnlock(self.mechaId, k) == false and mechaVoApi:checkPartCanCompose(self.mechaId, k) == true then
            flag = false
            local fade1 = CCFadeTo:create(0.5,155)
            local fade2 = CCFadeTo:create(0.5,255)
            v:runAction(CCRepeatForever:create(G_getActionSequence({fade1,fade2})))
        end
    end
end

function mechaComposeDialog:close(hasAnim)
    self:close2(hasAnim)
    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 183 then
        otherGuideMgr:toNextStep()
    end
end

function mechaComposeDialog:initTableView()
    
end