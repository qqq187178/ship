-- 活动组
acBundleDialog = commonDialog:new()

function acBundleDialog:new(bundleKey)
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self

    nc.bundleKey = bundleKey

    nc.data,nc.iconPosTb = acBundleVoApi:getAcDataAndPosTb(bundleKey)
    G_ap("public/acWorldCup22/board")
    G_ap("public/acWorldCup22/effect")

    G_ap("public/acZqjl")
    G_ap("public/hcgc/hggc_icon")
    G_ap("public/towerDefence/tdSelectChapter", 1, true)
    G_ap("public/acWorldCup22/acSjbtq")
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

    if self.titleLabel then
        self.titleLabel:setPositionY(self.titleLabel:getPositionY()+2)
    end
    
    -- G_addSp_noPlist(self.bgLayer,"public/acWorldCup22/worldCup_bkg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
    -- G_addSp(self.bgLayer,ccp(G_SW-10,G_SH-10),"worldCup_close1.png",{anchorCcp=ccp(1,1)})
    

    ----------------背景图--------------------
    G_addSp_noPlist(self.bgLayer,"public/acWorldCup22/worldCup_bkg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
    G_addSp(self.bgLayer,ccp(G_SW-10,G_SH-10),"worldCup_close1.png",{anchorCcp=ccp(1,1)})

    ----------------背景图--------------------
    local bkgStr = "public/acWorldCup22/acGroup_WC22_Bkg.png"
    if G_isGermony() then
        bkgStr = "public/acWorldCup22/acGroup_WC22_Bkg.png"
    end
    local bkg = G_addSp_noPlist(self.UIBkg, bkgStr, ccp(G_SW/2,G_SH-55), {anchorCcp=ccp(0.5,1)})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})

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

            local lbY=35
            --不同活动入口底图不同时，用下面这段
            -- if cellData.iconPosIdx%3 == 2 then
            --     G_addSp(self.UIBkg,self.iconPosTb[cellData.iconPosIdx],"2022WY_bg2.png",{anchorCcp=ccp(0.5,0.5)})
            --     lbY=15
            -- else
            --     G_addSp(self.UIBkg,self.iconPosTb[cellData.iconPosIdx],"2022WY_bg1.png",{anchorCcp=ccp(0.5,0.5)})
            --     lbY=5
            -- end

            local enterIcon = G_addSp(self.UIBkg, self.iconPosTb[cellData.iconPosIdx], cellData.icon, {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=enterIconFun,childNum=2})
            if cellData.key == "zqjl" then
                enterIcon:setAnchorPoint(ccp(0.5,1))
            end
            self.btnList[k] = enterIcon

            local acLable
            local lbPosTb = {
                    ccp(140.5, G_SH-561.5),
                    ccp(309.5, G_SH-244.5),
                    ccp(539.5, G_SH-371.5),
                    ccp(335.5, G_SH-465.5),
                    ccp(412.5, G_SH-887.5),
                    ccp(482.5, G_SH-635.5),
                    ccp(102.5, G_SH-762.5)
                }
                G_addSp(self.UIBkg,lbPosTb[k],"acGroup_WC22_wordBg.png",{anchorCcp=ccp(0.5,0.5),childNum=2})
                acLable = G_addWrapLb(self.UIBkg,lbPosTb[k], getlocal(cellData.name), G_getLS(22,14), 150,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=3})
            if acBundleVoApi2:acCanReward(cellData) == true then
                local pos = ccp(G_getW(enterIcon)-27, G_getH(enterIcon)-10)
                if cellData.key == "sjbzl" then--世界杯战令
                    pos = ccp(G_getW(enterIcon)-67, G_getH(enterIcon)-200)
                elseif cellData.key == "lhdk" then -- 联合对抗
                    pos = ccp(G_getW(enterIcon), G_getH(enterIcon)-84)
                elseif cellData.key == "sjbqd" then -- 世界杯签到
                    pos = ccp(G_getW(enterIcon)-120, G_getH(enterIcon)-10)
                end
                G_addSp(enterIcon, pos, "newNumBg.png", {anchorCcp=ccp(0, 0), childNum=10})
            end
        end
    end
    -- G_addMainBuildAnimateForSkin59(self.UIBkg,G_SW /2,G_SH /2)

    self:worldCupEffTotal()

    ----------------活动入口--------------------
    local function showBuyDialog()
        if acQsjcVoApi and acQsjcVoApi:acIsStop()==false then
            require "luascript/script/game/gamemodel/activity/acQsjcVoApi"
            acQsjcVoApi:showBuyDialog(self.layerNum+1)
        end
    end
    -- local iconBg = G_addSp(self.UIBkg, ccp(92, G_SH-200), "acSjbtq_icon.png", {anchorCcp=ccp(0.5,0.5),childNum=1,layerNum=self.layerNum,touchNum=3,callFun=buyIconFun})

    if acQsjcVoApi and acQsjcVoApi:acIsStop()==false then
        local a,b,lb=G_addBtn(self.UIBkg,self.layerNum,ccp(92, G_SH-120),getlocal("ac_sjbTq_btn"),"acSjbtq_icon.png","acSjbtq_icon.png",showBuyDialog,{anchorCcp=ccp(0.5,0.5),touchNum=3})
        lb:setPositionY(lb:getPositionY()-13)
    end
end

function acBundleDialog:worldCupEff(icon,key)
    if key == "lhdk" then
        local playTb = {}
        for i=1,10,1 do
            table.insert(playTb,i)
        end
        for i=1,25,1 do
            table.insert(playTb,10)
        end
        for i=1,10,1 do
            table.insert(playTb,11-i)
        end
        for i=1,15,1 do
            table.insert(playTb,1)
        end
        G_addOneEff(icon,ccp(-20,-10),60,"wc_lhbp_eff",{anchorCcp=ccp(0,0),playTb=playTb,isOne=true,isblend=false})
    end
    if key == "sjbqd" then
        local arr = CCArray:create()
        local anim1 = function()
            local playTb1 = {}
            for i=1,10,1 do
                table.insert(playTb1,i)
            end
            for i=1,10,1 do
                table.insert(playTb1,10)
            end
            local sp = G_addOneEff(icon,ccp(-6.5+icon:getContentSize().width/2,92),20,"wc_sjbqd_eff",{anchorCcp=ccp(0.5,0),playTb=playTb1,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
            local delay1_1 = CCDelayTime:create(1.5)
            local fade = CCFadeTo:create(0.5,0)
            local seq1 = CCSequence:createWithTwoActions(delay1_1,fade)
            sp:runAction(seq1)
        end
        local anim2 = function()
            local playTb2 = {}
            for i=1,10,1 do
                table.insert(playTb2,i)
            end
            for i=1,10,1 do
                table.insert(playTb2,10)
            end
            local sp = G_addOneEff(icon,ccp(4.5+icon:getContentSize().width/2,82.5),20,"wc_sjbqd_eff",{anchorCcp=ccp(0.5,0),playTb=playTb2,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
            local delay2_1 = CCDelayTime:create(1.5)
            local fade = CCFadeTo:create(0.33,0)
            local seq2 = CCSequence:createWithTwoActions(delay2_1,fade)
            sp:runAction(seq2)
        end
        local anim3 = function()
            local playTb3 = {}
            for i=1,10,1 do
                table.insert(playTb3,i)
            end
            for i=1,10,1 do
                table.insert(playTb3,10)
            end
            local sp = G_addOneEff(icon,ccp(15+icon:getContentSize().width/2,73),20,"wc_sjbqd_eff",{anchorCcp=ccp(0.5,0),playTb=playTb3,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
            local delay3_1 = CCDelayTime:create(1.5)
            local fade = CCFadeTo:create(0.5,0)
            local seq3 = CCSequence:createWithTwoActions(delay3_1,fade)
            sp:runAction(seq3)
        end
        local delay1 = CCDelayTime:create(1)
        local func1 = CCCallFunc:create(anim1)
        local delay2 = CCDelayTime:create(1)
        local func2 = CCCallFunc:create(anim2)
        local delay3 = CCDelayTime:create(1)
        local func3 = CCCallFunc:create(anim3)
        local delay4 = CCDelayTime:create(3)
        arr:addObject(delay1)
        arr:addObject(func1)
        arr:addObject(delay2)
        arr:addObject(func2)
        arr:addObject(delay3)
        arr:addObject(func3)
        arr:addObject(delay4)
        local seq = CCSequence:create(arr)
        icon:runAction(seq)
    end
    if key == "qsjc" then
        local arr = CCArray:create()
        local anim = function()
            G_addOneEff(icon,ccp(50,5),10,"wc_qsjc_eff",{anchorCcp=ccp(0.5,0),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end
        local delay1 = CCDelayTime:create(1.5)
        local func1 = CCCallFunc:create(anim)
        local delay2 = CCDelayTime:create(3)
        local func2 = CCCallFunc:create(anim)
        local delay3 = CCDelayTime:create(1.5)
        arr:addObject(delay1)
        arr:addObject(func1)
        arr:addObject(delay2)
        arr:addObject(func2)
        arr:addObject(delay3)
        local seq = CCSequence:create(arr)
        icon:runAction(seq)
    end
    if key == "activeShop2" then
        local arr = CCArray:create()
        local anim1 = function()
            G_addOneEff(icon,ccp(10,10),12,"wc_activeShop2_eff",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end
        local anim2 = function()
            local playTb = {}
            for i=1,12,1 do
                table.insert(playTb,13-i)
            end
            G_addOneEff(icon,ccp(10,10),12,"wc_activeShop2_eff",{anchorCcp=ccp(0,0),playTb=playTb,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end
        local delay1 = CCDelayTime:create(0.33)
        local func1 = CCCallFunc:create(anim1)
        local delay2 = CCDelayTime:create(4)
        local func2 = CCCallFunc:create(anim2)
        local delay3 = CCDelayTime:create(1.67)
        arr:addObject(delay1)
        arr:addObject(func1)
        arr:addObject(delay2)
        arr:addObject(func2)
        arr:addObject(delay3)
        local seq = CCSequence:create(arr)
        icon:runAction(seq)
    end
    if key == "tjlb" then
        local arr = CCArray:create()
        local anim = function()
            G_addOneEff(icon,ccp(-11,32),10,"wc_tjlb_eff",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end 
        local func1 = CCCallFunc:create(anim)
        local delay1 = CCDelayTime:create(3)
        local func2 = CCCallFunc:create(anim)
        local delay2 = CCDelayTime:create(3)
        arr:addObject(func1)
        arr:addObject(delay1)
        arr:addObject(func2)
        arr:addObject(delay2)
        local seq = CCSequence:create(arr)
        icon:runAction(seq)
    end
    if key == "sjbzl" then
        local playTb = {}
        for i=1,10,1 do
            table.insert(playTb,i)
        end
        for i=1,20,1 do
            table.insert(playTb,10)
        end
        for i=1,10,1 do
            table.insert(playTb,11-i)
        end
        for i=1,20,1 do
            table.insert(playTb,1)
        end
        G_addOneEff(icon,ccp(-6,-8),60,"wc_sjbzl_eff",{anchorCcp=ccp(0,0),playTb=playTb,isOne=true,isblend=false})
    end
    if key == "zqjl" then
        local arr = CCArray:create()
        local arr1 = CCArray:create()
        local arr2 = CCArray:create()
        local scale1 = CCScaleTo:create(0.16,1.05,0.9)
        local scale2 = CCScaleTo:create(0.1,0.95,1.05)
        local scale3 = CCScaleTo:create(0.17,1.05,0.95)
        local scale4 = CCScaleTo:create(0.16,0.95,1.05)
        local scale5 = CCScaleTo:create(0.07,1.05,0.95)
        local scale6 = CCScaleTo:create(0.2,1,1)
        local pos1 = CCMoveTo:create(0.16,CCPointMake(308.5,G_SH-114))
        local pos2 = CCMoveTo:create(0.26,CCPointMake(308.5,G_SH-87))
        local pos3 = CCMoveTo:create(0.23,CCPointMake(308.5,G_SH-114))
        arr1:addObject(scale1)
        arr1:addObject(scale2)
        arr1:addObject(scale3)
        arr1:addObject(scale4)
        arr1:addObject(scale5)
        arr1:addObject(scale6)
        arr2:addObject(pos1)
        arr2:addObject(pos2)
        arr2:addObject(pos3)
        local seq1 = CCSequence:create(arr1)
        local seq2 = CCSequence:create(arr2)
        local spw1 = CCSpawn:createWithTwoActions(seq1,seq2)
        local spw2 = CCSpawn:createWithTwoActions(seq1,seq2)
        local delay1 = CCDelayTime:create(0.5)
        local delay2 = CCDelayTime:create(3.33)
        local delay3 = CCDelayTime:create(2.17)
        arr:addObject(delay1)
        arr:addObject(spw1)
        arr:addObject(delay2)
        arr:addObject(spw2)
        arr:addObject(delay3)
        local seq = CCSequence:create(arr)
        icon:runAction(seq)
    end
end

function acBundleDialog:worldCupEffTotal()
    local func = function()
        for k,v in pairs(self.data) do
            self.btnList[k]:stopAllActions()
            self:worldCupEff(self.btnList[k],v.key)
        end 
    end
    local callFunc = CCCallFunc:create(func)
    local delay = CCDelayTime:create(7)
    local seq = CCSequence:createWithTwoActions(callFunc,delay)
    local rep = CCRepeatForever:create(seq)
    self.bgLayer:runAction(rep)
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


    G_rp("public/acWorldCup22/board")
    G_rp("public/acWorldCup22/effect")

    G_rp("public/acZqjl")
    G_rp("public/hcgc/hggc_icon")
    G_rp("public/towerDefence/tdSelectChapter", 1)
    G_rp("public/acWorldCup22/acSjbtq")

    self = nil
end
