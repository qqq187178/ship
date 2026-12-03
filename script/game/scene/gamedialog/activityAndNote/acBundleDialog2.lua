-- 活动组
acBundleDialog2 = commonDialog:new()

function acBundleDialog2:new()
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self

    nc.data,nc.iconPosTb = acBundleVoApi2:getAcDataAndPosTb(1)
   
    G_ap("public/acGroupTen/acGroupTen")
    G_ap("public/acGroupTen/acGroupTenEff")
    return nc;
end

function acBundleDialog2:initTableView()
     if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:initMainContent()
end

function acBundleDialog2:initMainContent()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    ----------------背景图--------------------
    local bkgSp = G_addSp_noPlist(self.bgLayer,"public/acGroupTen/acGroupTenBkg.jpg",ccp(0,G_SH-80),{anchorCcp=ccp(0,1)})
    bkgSp:setScaleY(G_SH/(G_getH(bkgSp)-80))
    -- G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})

    ----------------背景图--------------------



    ----------------活动入口--------------------
    self.btnList = {}
    -- self.lock = true
    for k, v in pairs(self.data) do
        local cellData = v
        if cellData.iconPosIdx then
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
                    acBundleVoApi2:enterIconFun(cellData,closeCallFunc,acVo,voApi,self.layerNum)
                    -- print("释放按钮")
                    -- self.lock = true
                end)
                local seq2 = CCSequence:createWithTwoActions(seq,cb)
                self.btnList[k]:runAction(seq2)
            end
            -- if cellData.iconBgPic then
            --     G_addSp(self.UIBkg, self.iconPosTb[cellData.iconPosIdx], cellData.iconBgPic, {anchorCcp=ccp(0.5,0.5)})
            -- end
            local enterIcon = G_addSp(self.UIBkg, self.iconPosTb[cellData.iconPosIdx], cellData.icon, {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=enterIconFun,childNum=2})
            self:addBtnEff(enterIcon, cellData)
            if cellData.key == "zqjl" then
                enterIcon:setAnchorPoint(ccp(0.5,1))
            end
            self.btnList[k] = enterIcon

            local acLable
            local lbPosTb = {}
            if G_isZhCNorZhTW() == true then
                lbPosTb = {
                    ccp(self.iconPosTb[1].x, self.iconPosTb[1].y+50), -- 活跃商店
                    ccp(self.iconPosTb[2].x, self.iconPosTb[2].y-50), -- 珍宝箱
                    ccp(self.iconPosTb[3].x+50, self.iconPosTb[3].y-50), -- 至臻精选2
                    ccp(self.iconPosTb[4].x-50, self.iconPosTb[4].y-90), -- 航海基金
                    ccp(self.iconPosTb[5].x, self.iconPosTb[5].y-120), -- 七日登陆
                    ccp(self.iconPosTb[6].x, self.iconPosTb[6].y-50), -- 充值返利
                    ccp(self.iconPosTb[7].x-100, self.iconPosTb[7].y-150), --心路历程
                    ccp(self.iconPosTb[8].x-30, self.iconPosTb[8].y-10), -- 小试牛刀
                    ccp(self.iconPosTb[9].x-100, self.iconPosTb[9].y-90), -- 活跃任务
                    ccp(self.iconPosTb[10].x-80, self.iconPosTb[10].y-30), -- 联合利剑
                }
            else
                lbPosTb = {
                    ccp(self.iconPosTb[1].x, self.iconPosTb[1].y+50), -- 活跃商店
                    ccp(self.iconPosTb[2].x, self.iconPosTb[2].y-50), -- 珍宝箱
                    ccp(self.iconPosTb[3].x+50, self.iconPosTb[3].y-50), -- 至臻精选2
                    ccp(self.iconPosTb[4].x-50, self.iconPosTb[4].y-90), -- 航海基金
                    ccp(self.iconPosTb[5].x, self.iconPosTb[5].y-120), -- 七日登陆
                    ccp(self.iconPosTb[6].x, self.iconPosTb[6].y-50), -- 充值返利
                    ccp(self.iconPosTb[7].x-100, self.iconPosTb[7].y-150), --心路历程
                    ccp(self.iconPosTb[8].x-30, self.iconPosTb[8].y-10), -- 小试牛刀
                    ccp(self.iconPosTb[9].x-100, self.iconPosTb[9].y-90), -- 活跃任务
                    ccp(self.iconPosTb[10].x-80, self.iconPosTb[10].y-30), -- 联合利剑
                }
            end
            G_addSp(self.UIBkg, lbPosTb[k], "acGroupTen_btn_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
            acLable = G_addWrapLb(self.UIBkg,lbPosTb[k], getlocal(cellData.name), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=12})
            if acBundleVoApi2:acCanReward(cellData) == true then
                local pos = ccp(G_getW(enterIcon)-27, G_getH(enterIcon)-10)
                if cellData.key == "tthq" then
                    pos = ccp(190, 205)
                end
                G_addSp(enterIcon, pos, "newNumBg.png", {anchorCcp=ccp(0, 0), childNum=10})
            end
        end
    end
    
end

function acBundleDialog2:addBtnEff(btn, cellData)
    if cellData.key=="lhljBox" then
        btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=2})
        G_addOneEff(btn, G_getC(btn), 10, "acGroupTen_eff_lhljBox", {delay = 0.1, chilNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="activeTask" then
        btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        local playTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(btn, ccp(115, G_getH(btn)-52), 34, "acGroupTen_eff_activeTask", {delay = 0.1, chilNum=3, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="xsnd" then
        btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        local playTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(btn, ccp(32,G_getH(btn)-28), 29, "acGroupTen_eff_xsnd", {delay = 0.1, chilNum=3, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="wwyf" then
        btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        G_addOneEff(btn, ccp(G_getW(btn)*0.5+15, G_getH(btn)*0.5+35), 10, "acGroupTen_eff_wwyf", {delay = 0.1, chilNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="sznczfl" then
        -- btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        G_addOneEff(btn, G_getC(btn), 10, "acGroupTen_eff_sznczfl", {delay = 0.1, chilNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="tthq" then
        btn:setOpacity(0)
        local playTb = {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,3,4,5,6,7,8,9,10}
        G_addOneEff(btn, G_getC(btn), 24, "acGroupTen_eff_tthq", {delay = 0.1, chilNum=3, playTb=playTb, isblend=false})
    elseif cellData.key=="hhjj" then
        btn:setOpacity(0)
        G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        G_addOneEff(btn, ccp(G_getW(btn)*0.5, G_getH(btn)*0.33), 10, "acGroupTen_eff_hhjj", {delay = 0.1, chilNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    elseif cellData.key=="tjlb" then
        btn:setOpacity(0)
        -- G_addSp(btn, ccp(0,0), cellData.icon, {anchorCcp=ccp(0,0), childNum=0})
        local playTb = {1,1,1,1,1,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,44,44,44,44,44,44,44,44,44,44,44}
        G_addOneEff(btn, G_getC(btn), 60, "acGroupTen_effa_tjlb", {delay = 0.1, chilNum=3, playTb=playTb, isblend=false})

        local playTb = {11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,11,1,2,3,4,5,6,7,8,9,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10,10}
        G_addOneEff(btn, G_getC(btn), 60, "acGroupTen_effb_tjlb", {delay = 0.1, chilNum=4, playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    
end

function acBundleDialog2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,ptb) == false then
        return
    end
    self:initMainContent()

end

function acBundleDialog2:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rp("public/acGroupTen/acGroupTen")
    G_rp("public/acGroupTen/acGroupTenEff")
    self = nil
end
