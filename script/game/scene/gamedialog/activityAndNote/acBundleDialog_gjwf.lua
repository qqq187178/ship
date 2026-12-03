-- 活动组
acBundleDialog = commonDialog:new()

function acBundleDialog:new(bundleKey)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self

    nc.bundleKey = bundleKey

    nc.data,nc.iconPosTb = acBundleVoApi:getAcDataAndPosTb(bundleKey)
   
    G_ap("public/acGroupTen/acGroupTen")
    G_ap("public/acGroupTen/acGroupTenEff")
    return nc;
end

function acBundleDialog:initTableView()
     if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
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
    local bkgSp = G_addSp_noPlist(self.bgLayer,"public/acGroupTen/acGroupTenBkg.jpg",ccp(0,G_SH-80),{anchorCcp=ccp(0,1)})
    ----------------背景图--------------------

    local lbPosTb = {}
    if G_isZhCNorZhTW() == true then
        lbPosTb = {
            ccp(self.iconPosTb[1].x, self.iconPosTb[1].y+50), -- 活跃商店
            ccp(self.iconPosTb[2].x, self.iconPosTb[2].y-50), -- 珍宝箱
            ccp(self.iconPosTb[3].x+50, self.iconPosTb[3].y-50), -- 至臻精选2
            ccp(self.iconPosTb[4].x-50, self.iconPosTb[4].y-90), -- 航海基金
            ccp(self.iconPosTb[5].x, self.iconPosTb[5].y-120), -- 七日登陆
            ccp(self.iconPosTb[6].x, self.iconPosTb[6].y-50), -- 充值返利
            ccp(self.iconPosTb[7].x-30, self.iconPosTb[7].y-10), -- 小试牛刀
            ccp(self.iconPosTb[8].x-100, self.iconPosTb[8].y-90), -- 活跃任务
            ccp(self.iconPosTb[9].x, self.iconPosTb[9].y+20), -- 挂机
        }
    else
        lbPosTb = {
           ccp(self.iconPosTb[1].x, self.iconPosTb[1].y+50), -- 活跃商店
            ccp(self.iconPosTb[2].x, self.iconPosTb[2].y-50), -- 珍宝箱
            ccp(self.iconPosTb[3].x+50, self.iconPosTb[3].y-50), -- 至臻精选2
            ccp(self.iconPosTb[4].x-50, self.iconPosTb[4].y-90), -- 航海基金
            ccp(self.iconPosTb[5].x, self.iconPosTb[5].y-120), -- 七日登陆
            ccp(self.iconPosTb[6].x, self.iconPosTb[6].y-50), -- 充值返利
            ccp(self.iconPosTb[7].x-30, self.iconPosTb[7].y-10), -- 小试牛刀
            ccp(self.iconPosTb[8].x-100, self.iconPosTb[8].y-90), -- 活跃任务
            ccp(self.iconPosTb[9].x-80, self.iconPosTb[9].y-30), -- 挂机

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
                self.btnList[k] = enterIcon

                local nameBgSp = G_addSp(self.UIBkg, lbPosTb[k], "acGroupTen_btn_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
                local acName = zdyhdzVoApi:getAcNameByKey(cellData.key)
                if cellData.name ~= nil then
                    acName = cellData.name
                end
                local acLable = G_addWrapLb(self.UIBkg,lbPosTb[k], getlocal(acName), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=12})
                if acBundleVoApi:acCanReward(cellData) == true then
                    G_addSp(self.UIBkg, ccp(lbPosTb[k].x+G_getW(nameBgSp)/2-50,lbPosTb[k].y+G_getH(nameBgSp)/2-5), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=13})
                end
            end
        end
    end
    
end

function acBundleDialog:addBtnEff(btn, cellData)
    if cellData.key=="gjwf" then
        btn:setOpacity(0)
        local main6Sp = G_addSp(btn, getCenterPoint(btn), "acGroupTen_ani6Main.png", {anchorCcp = ccp(0.5, 0.5)})
        local playTb61 = {0,0,1,1,2,3,3,4,4,5 ,5,5,5,5,5,5,5,5,5,5 ,5,5,5,5,5,5,5,5,5,5 ,5,4,4,3,3,2,1,1,0,0 ,0,0,0,0,0,0,0,0,0,0 ,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
        G_addOneEff(main6Sp, ccp(G_getW(main6Sp)/2,G_getH(main6Sp)/2), 80, "acGroupTen_ani6C_", {playTb=playTb61,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.0})
        local main6Sp2 = G_addOneEff(main6Sp, ccp(G_getW(main6Sp)/2,G_getH(main6Sp)/2), 80, "acGroupTen_ani6A_", {playTb=playTb61,startIdx=1,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.0})
        local function showSmoke1()
            main6Sp2:setVisible(false)
            G_addOneEff(main6Sp, ccp(G_getW(main6Sp)/2,G_getH(main6Sp)/2),9, "acGroupTen_ani6B_", {isOne=true,startIdx=5,isblend=false,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.0})
        end
        local function showSp()
            main6Sp2:setVisible(true)
        end
        local function showSmoke2()
            G_addOneEff(main6Sp, ccp(300,145),46, "acGroupTen_ani6D_", {isOne=true,startIdx=38,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1.0})
        end
        local callFunc61 = CCCallFuncN:create(showSmoke1)
        local callFunc62 = CCCallFuncN:create(showSp)
        local callFunc63 = CCCallFuncN:create(showSmoke2)
        local delay61 = CCDelayTime:create(1.6)
        local delay62 = CCDelayTime:create(0.4)
        local delay63 = CCDelayTime:create(5.9)
        local delay64 = CCDelayTime:create(0.1)
        local acArr61=CCArray:create()
        acArr61:addObject(delay61)
        acArr61:addObject(callFunc61)
        acArr61:addObject(delay64)
        acArr61:addObject(callFunc63)
        acArr61:addObject(delay62)
        acArr61:addObject(callFunc62)
        acArr61:addObject(delay63)
        main6Sp:runAction(CCRepeatForever:create(CCSequence:create(acArr61)))
    elseif cellData.key == "hllx" then
        -- 静态图
        local stayPicTb = {{2, 1}, {5, 2}, {7, 3}, {10, 9}, {11, 10}}
        for k, v in pairs(stayPicTb) do
            G_addSp(btn, getCenterPoint(btn), "acGroupTen_eff_hllx"..v[1]..".png", {anchorCcp=ccp(0.5, 0.5), childNum=v[2], noTouch=true})
        end
        
        local otherTb = {
            {picIdx = 3, firstStay = 0.3, childNum=4},
            {picIdx = 4, firstStay = 0.4, childNum=5},
            {picIdx = 1, firstStay = 0.5, childNum=6},
            {picIdx = 6, firstStay = 0.4, childNum=7},
            {picIdx = 9, firstStay = 0.3, childNum=8},
            {picIdx = 8, firstStay = 0.2, childNum=11},
        }
        for k, v in pairs(otherTb) do
            local sp = G_addSp(btn, getCenterPoint(btn), "acGroupTen_eff_hllxPic"..v.picIdx.."_0.png", {anchorCcp=ccp(0.5, 0.5), childNum=v.childNum, noTouch=true})
            local picStr = "acGroupTen_eff_hllxPic"..v.picIdx.."_"
            local playTime = 0.8
            local seq1 = G_getImageSequenceAnimate(picStr,0,0,v.firstStay)
            local seq2 = G_getImageSequenceAnimate(picStr,1,4,0.2)
            local seq2 = G_getImageSequenceAnimate(picStr,5,5, 3-0.8-v.firstStay)
            
            sp:runAction(CCRepeatForever:create(G_getActionSequence({seq1,seq2,seq3})))
        end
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
    G_rp("public/acGroupTen/acGroupTen")
    G_rp("public/acGroupTen/acGroupTenEff")
    self = nil
end
