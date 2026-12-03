-- 活动组
acBundleDialog = commonDialog:new()

function acBundleDialog:new(bundleKey)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self

    nc.bundleKey = bundleKey

    nc.data,nc.iconPosTb = acBundleVoApi:getAcDataAndPosTb(bundleKey)
   
    G_ap("public/acGroupImages/newYear_2026/acGroup_newYear2026")
    G_ap("public/acGroupImages/newYear_2026/acGroup_newYear2026_eff")
    return nc;
end

function acBundleDialog:initTableView()
     if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.titleLabel:setVisible(false)
    self.bgLayer:reorderChild(self.closeBtn,12)
    self:initMainContent()
end

function acBundleDialog:initMainContent()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    ----------------背景图--------------------
    local bkgSp = G_addSp_noPlist(self.bgLayer,"public/acGroupImages/newYear_2026/acGroup_newYear_mainBg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
    ----------------背景图--------------------

    local lbPosTb = {}
    if G_isZhCNorZhTW() == true then
        lbPosTb = {
            ccp(self.iconPosTb[1].x, self.iconPosTb[1].y), -- 活跃商店
            ccp(self.iconPosTb[2].x-7, self.iconPosTb[2].y-134.5), -- 珍宝箱
            ccp(self.iconPosTb[3].x+17, self.iconPosTb[3].y-84.5), -- 至臻精选2
            ccp(self.iconPosTb[4].x-80, self.iconPosTb[4].y-62), -- 好礼连线
            ccp(self.iconPosTb[5].x+32, self.iconPosTb[5].y-43), -- 充值返利
            ccp(self.iconPosTb[6].x-7.5, self.iconPosTb[6].y-98.5), -- 海钓时光
            ccp(self.iconPosTb[7].x+17.5, self.iconPosTb[7].y-92.5), -- 活跃任务
            ccp(self.iconPosTb[8].x-101.5, self.iconPosTb[8].y-23.5), -- 皮肤专卖
            ccp(self.iconPosTb[9].x+16, self.iconPosTb[9].y-126), -- 航海基金
        }
    else
        lbPosTb = {
            ccp(self.iconPosTb[1].x, self.iconPosTb[1].y), -- 活跃商店
            ccp(self.iconPosTb[2].x-7, self.iconPosTb[2].y-134.5), -- 珍宝箱
            ccp(self.iconPosTb[3].x+17, self.iconPosTb[3].y-84.5), -- 至臻精选2
            ccp(self.iconPosTb[4].x-80, self.iconPosTb[4].y-62), -- 好礼连线
            ccp(self.iconPosTb[5].x+32, self.iconPosTb[5].y-43), -- 充值返利
            ccp(self.iconPosTb[6].x-7.5, self.iconPosTb[6].y-98.5), -- 海钓时光
            ccp(self.iconPosTb[7].x+17.5, self.iconPosTb[7].y-92.5), -- 活跃任务
            ccp(self.iconPosTb[8].x-101.5, self.iconPosTb[8].y-23.5), -- 皮肤专卖
            ccp(self.iconPosTb[9].x+16, self.iconPosTb[9].y-126), -- 航海基金
        }
    end

    ----------------活动入口--------------------
    self.btnList = {}
    -- self.lock = true
    for k, v in pairs(self.data) do
        local cellData = v
        if cellData.iconPosIdx then
            if G_isGermony() == true and cellData.key == "wwyf" then
            else
                local function closeCallFunc()
                    self:updateUI()
                end
                local function enterIconFun()
                    -- print(self.lock)
                    -- if self.lock == false then
                    --     do return end
                    -- end
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    -- print("锁定按钮")
                    -- self.lock = false
                    local arr = CCArray:create()
                    self.btnList[k]:stopAllActions()
                    local sc1 = CCScaleTo:create(0.1,1.08)
                    local sc2 = CCScaleTo:create(0.1,0.98)
                    local sc3 = CCScaleTo:create(0.1,1.04)
                    local sc4 = CCScaleTo:create(0.1,1)
                    arr:addObject(sc1)
                    arr:addObject(sc2)
                    arr:addObject(sc3)
                    arr:addObject(sc4)
                    local seq = CCSequence:create(arr)
                    local cb = CCCallFunc:create(function ()
                        local acVo = activityVoApi:getActivityVo(cellData.key)
                        local voApi = activityVoApi:getVoApiByType(cellData.key)
                        acBundleVoApi:enterIconFun(cellData,closeCallFunc,acVo,voApi,self.layerNum)
                        -- print("释放按钮")
                        -- self.lock = true
                    end)
                    local seq2 = CCSequence:createWithTwoActions(seq,cb)
                    self.btnList[k]:runAction(seq2)
                end

                local enterIcon = G_addSp(self.UIBkg, self.iconPosTb[cellData.iconPosIdx], cellData.icon, {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=enterIconFun,childNum=2})
                self:addBtnEff(enterIcon, cellData)
                if cellData.key == "activeShop" then
                    enterIcon:setOpacity(0)
                    G_addScale9Sp(bkgSp, ccp(0, G_getH(bkgSp)-280), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(235, 448), {opacity=0, layerNum=self.layerNum, touchNum=4, callFun=enterIconFun, anchorCcp=ccp(0, 0.5)} )
                elseif cellData.key == "zzjx2" then
                    enterIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
                end
                self.btnList[k] = enterIcon

                local nameBgSp = G_addSp(self.UIBkg, lbPosTb[k], "icon_newYear_lbBg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
                local acName = zdyhdzVoApi:getAcNameByKey(cellData.key)
                if cellData.name ~= nil then
                    acName = cellData.name
                end
                local acLable = G_addWrapLb(self.UIBkg,lbPosTb[k], getlocal(acName), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=12, fColor=ccc3(99, 45, 16)})
                if acBundleVoApi:acCanReward(cellData) == true then
                    G_addSp(self.UIBkg, ccp(lbPosTb[k].x+G_getW(nameBgSp)/2-50,lbPosTb[k].y+G_getH(nameBgSp)/2-5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=13})
                end
            end
        end
    end

    -- 烟花
    local posCfg = {
        {ccp(140, G_getH(bkgSp)), 0, 19, 2},
        {ccp(530, G_getH(bkgSp)-100), 0.5, 9, 2.5},
        {ccp(230, G_getH(bkgSp)-65), 1, 9, 2},
        {ccp(600, G_getH(bkgSp)-20), 1.5, 9, 1.5}
    }
    for i = 1, #posCfg, 1 do
        local effSp = G_addSp(bkgSp, posCfg[i][1], "newYear2026_eff_firework"..i.."_0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        effSp:setOpacity(0)
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
        local seq = G_getImageSequenceAnimate("newYear2026_eff_firework"..i.."_", 0, posCfg[i][3], 0.1)
        local function showSp()
            effSp:setOpacity(255)
        end

        local function hideSp()
            effSp:setOpacity(0)
        end
        effSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(posCfg[i][2]), CCCallFunc:create(showSp), seq, CCCallFunc:create(hideSp), CCDelayTime:create(posCfg[i][4])})))
    end
end

function acBundleDialog:addBtnEff(btn, cellData)
    if cellData.key=="activeTask" then
        -- 鞭炮glow
        G_addOneEff(btn, ccp(G_getW(btn)*0.5+77.5, G_getH(btn)*0.5-7.5), 9, "newYear2026_eff_firecracker_", {delay = 0.1, startIdx=0, chilNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="zzjx2" then
        local effSp = G_addSp(btn, ccp(G_getW(btn)*0.5-4, G_getH(btn)*0.5+114.5), "newYear2026_eff_zzjx2_0.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, noTouch=true})
        effSp:setOpacity(0)
        local seq = G_getImageSequenceAnimate("newYear2026_eff_zzjx2_", 0, 9, 0.1)
        local function showSp()
            effSp:setOpacity(255)
        end

        local function hideSp()
            effSp:setOpacity(0)
        end
        effSp:runAction(CCRepeatForever:create(G_getActionSequence({CCDelayTime:create(1.5), CCCallFunc:create(showSp), seq, CCCallFunc:create(hideSp)})))
    elseif cellData.key=="xsnd" then
        btn:setOpacity(0)
        G_addOneEff(btn, G_getC(btn), 9, "newYear2026_eff_tjlb_", {delay = 0.2, startIdx=0, chilNum=3, isblend=false})
    end
    
end

function acBundleDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self,ptb) == false then
        return
    end
    self:initMainContent()

end

function acBundleDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rp("public/acGroupImages/newYear_2026/acGroup_newYear2026")
    G_rp("public/acGroupImages/newYear_2026/acGroup_newYear2026_eff")
    G_rj("public/acGroupImages/newYear_2026/acGroup_newYear_mainBg.jpg")
    self = nil
end
