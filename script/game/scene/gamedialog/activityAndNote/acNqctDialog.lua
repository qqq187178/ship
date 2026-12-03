-- 牛气冲天
acNqctDialog=commonDialog:new()

function acNqctDialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.rewardListCfg = nil
    self.needReachToRecord = true
    self.refreshCallFunc=refreshCallFunc
    self.initFlag = false

    self.fleetPlist = boatSkinVoApi:loadInfoSkinPlist("a10074")
    G_ap("public/acNqctV2/acNqctV2")
    G_ap("public/acNqctV3/acNqctV3")
    G_ap("public/acNqctV3/acNqctV5Eff")
    -- G_ap("public/acNqctV3/acNqctV8Eff")
    -- G_ap("public/acNqctV3/acNqctV9Eff")
    -- G_ap("public/acNqctV3/acNqctV10Eff")
    G_ap("public/acNqctV3/acNqctV12Eff")

    G_ap("public/newYearImages_2021/newYearImages_2021",1)
    G_ap("public/newYearImages_2021/newYearImages2_2021",1)
    spriteController:addPlist("public/acWyjz/acWyjz4.plist")
    spriteController:addTexture("public/acWyjz/acWyjz4.pvr.ccz")

    return nc
end 

function acNqctDialog:initTableView()
    local function realSwitchSubTab()
        if self:checkCanRefresh() == true then
            self:initTitle()
            self.initFlag = true
            -- self:updateUI()
        end
    end
    acNqctVoApi:requestInitData(realSwitchSubTab)
end

function acNqctDialog:initTitle()
    local vo=acNqctVoApi:getAcVo()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- if self.closeBtnItem then
    --     self.closeBtnItem:setVisible(false)
    --     self.closeBtnItem:setEnabled(false)
    -- end
    -- 标题背景
    local function nilFunc()
    end
    local titleBg
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        titleBg = G_addSp_noPlist(self.bgLayer, "public/newYearImages_2021/ac_newYear2021_titleBg.png", ccp(G_VisibleSizeWidth*0.5,G_SH), {anchorCcp=ccp(0.5,1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version > 1 then
        titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_nqct_v2_titleBg.png",CCRect(318, 78, 2, 1),function()end);--78
        titleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,610))
        titleBg:setAnchorPoint(ccp(0.5,1))
        titleBg:setPosition(G_SW/2,G_SH)
        self.bgLayer:addChild(titleBg)
        local fillBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_nqct_v2_fill.png",CCRect(1, 1, 1, 1),function()end);--78
        fillBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_SH - 610))
        fillBg:setAnchorPoint(ccp(0.5,1))
        fillBg:setPosition(G_SW/2,G_SH - 610)
        self.bgLayer:addChild(fillBg)
        titleBg:setOpacity(0)
    end

    -- 关闭按钮
    -- local function close()
    --     PlayEffect(audioCfg.mouseClick)
    --     if self.closeCallFunc then
    --         self.closeCallFunc()
    --     end
    --     self:close()
    -- end
    -- local closeBtnItem = GetButtonItem("ac_nqct_v2_closeBtn.png", "ac_nqct_v2_closeBtn_down.png", "ac_nqct_v2_closeBtn_down.png", close, nil, nil, nil);
    -- closeBtnItem:setPosition(0, 0)
    -- closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    -- self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- self.closeBtn:setPosition(ccp(G_getW(titleBg) - 25, G_getH(titleBg)-15))
    -- titleBg:addChild(self.closeBtn, 3)

    -- 标题颜色
    -- self.titleLabel:setColor(ccc3(255, 231, 183))

    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)

    -- banner
    if vo and vo.acCfg and vo.acCfg.version <= 4 then
        for i = 1, 4 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v4_banner_"..i..".jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
        end
    end

    if vo and vo.acCfg and vo.acCfg.version == 5 then
        for i = 1, 3 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v5_banner_"..i..".jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
        end
        for i= 1,3 do
            self["eff"..i] = G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth*0.5,sy - 170),"fire"..i.."_00.png",{anchorCcp=ccp(0.5,0.5)})
            local repeatForever = G_getImageSequenceAnimate("fire"..i.."_0",0,9,0.1,true)
            self["eff"..i]:runAction(repeatForever)
            self["eff"..i]:setVisible(false)
        end
    end
    if vo and vo.acCfg and vo.acCfg.version == 6 then
        G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v6_banner.jpg",ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
        for i = 1, 3 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v6_banner"..i..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
            
        end
        self.eff1 = CCNode:create()
        self.bgLayer:addChild(self.eff1)
        local acArr1 = CCArray:create()
        local cb1_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(318,G_SH-153),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75})
        end)
        local del1_1 = CCDelayTime:create(0.167)
        local cb1_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(220,G_SH-120),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
        end)
        local del1_2 = CCDelayTime:create(0.163)
        local cb1_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(450,G_SH-152),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75})
        end)
        local del1_3 = CCDelayTime:create(2.67)
        acArr1:addObject(cb1_1)
        acArr1:addObject(del1_1)
        acArr1:addObject(cb1_2)
        acArr1:addObject(del1_2)
        acArr1:addObject(cb1_3)
        acArr1:addObject(del1_3)
        local seq1 = CCSequence:create(acArr1)
        local rep1 = CCRepeatForever:create(seq1)
        self.eff1:runAction(rep1)
        self.eff1:setVisible(false)

        self.eff2 = CCNode:create()
        self.bgLayer:addChild(self.eff2)
        local acArr2 = CCArray:create()
        local cb2_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(261,G_SH-182),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.9,rotation=-10})
        end)
        local del2_1 = CCDelayTime:create(0.167)
        local cb2_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(494,G_SH-167),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=5})
        end)
        local del2_2 = CCDelayTime:create(0.163)
        local cb2_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(175,G_SH-185),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
        end)
        local del2_3 = CCDelayTime:create(0.17)
        local cb2_4 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(370,G_SH-135),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del2_4 = CCDelayTime:create(0.17)
        local cb2_5 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(214,G_SH-152),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=15})
        end)
        local del2_5 = CCDelayTime:create(2.33)
        
        acArr2:addObject(cb2_1)
        acArr2:addObject(del2_1)
        acArr2:addObject(cb2_2)
        acArr2:addObject(del2_2)
        acArr2:addObject(cb2_3)
        acArr2:addObject(del2_3)
        acArr2:addObject(cb2_4)
        acArr2:addObject(del2_4)
        acArr2:addObject(cb2_5)
        acArr2:addObject(del2_5)
        local seq2 = CCSequence:create(acArr2)
        local rep2 = CCRepeatForever:create(seq2)
        self.eff2:runAction(rep2)
        self.eff2:setVisible(false)

        self.eff3 = CCNode:create()
        self.bgLayer:addChild(self.eff3)
        local acArr3 = CCArray:create()
        local cb3_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(206,G_SH-162),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_1 = CCDelayTime:create(0.1)
        local cb3_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(509,G_SH-148),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.85,rotation=10})
        end)
        local del3_2 = CCDelayTime:create(0.1)
        local cb3_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(360,G_SH-174),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_3 = CCDelayTime:create(0.1)
        local cb3_4 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(248,G_SH-203),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
        end)
        local del3_4 = CCDelayTime:create(0.1)
        local cb3_5 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(326,G_SH-138),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_5 = CCDelayTime:create(0.1)
        local cb3_6 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(433,G_SH-155),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
        end)
        local del3_6 = CCDelayTime:create(0.1)
        local cb3_7 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(120,G_SH-187),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.65,rotation=-18})
        end)
        local del3_7 = CCDelayTime:create(0.1)
        local cb3_8 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(560,G_SH-170),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.6,rotation=10})
        end)
        local del3_8 = CCDelayTime:create(0.1)
        local cb3_9 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(252,G_SH-128),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=-20})
        end)
        local del3_9 = CCDelayTime:create(0.1)
        local cb3_10 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(442,G_SH-90),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_10 = CCDelayTime:create(0.1)
        local cb3_11 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(178,G_SH-195),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45,rotation=-10})
        end)
        local del3_11 = CCDelayTime:create(2)
        
        acArr3:addObject(cb3_1)
        acArr3:addObject(del3_1)
        acArr3:addObject(cb3_2)
        acArr3:addObject(del3_2)
        acArr3:addObject(cb3_3)
        acArr3:addObject(del3_3)
        acArr3:addObject(cb3_4)
        acArr3:addObject(del3_4)
        acArr3:addObject(cb3_5)
        acArr3:addObject(del3_5)
        acArr3:addObject(cb3_6)
        acArr3:addObject(del3_6)
        acArr3:addObject(cb3_7)
        acArr3:addObject(del3_7)
        acArr3:addObject(cb3_8)
        acArr3:addObject(del3_8)
        acArr3:addObject(cb3_9)
        acArr3:addObject(del3_9)
        acArr3:addObject(cb3_10)
        acArr3:addObject(del3_10)
        acArr3:addObject(cb3_11)
        acArr3:addObject(del3_11)
        local seq3 = CCSequence:create(acArr3)
        local rep3 = CCRepeatForever:create(seq3)
        self.eff3:runAction(rep3)
        self.eff3:setVisible(false)
    end
    if vo and vo.acCfg and vo.acCfg.version == 7 then
        G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v7_banner.jpg",ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
        for i = 1, 3 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v7_banner"..i..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
        end
        self.eff1 = CCNode:create()
        self.bgLayer:addChild(self.eff1)
        local acArr1 = CCArray:create()
        local cb1_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(295,G_SH-150),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75})
        end)
        local del1_1 = CCDelayTime:create(0.167)
        local cb1_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(220,G_SH-120),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.5})
        end)
        local del1_2 = CCDelayTime:create(0.163)
        local cb1_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff1,ccp(450,G_SH-152),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75})
        end)
        local del1_3 = CCDelayTime:create(2.67)
        acArr1:addObject(cb1_1)
        acArr1:addObject(del1_1)
        acArr1:addObject(cb1_2)
        acArr1:addObject(del1_2)
        acArr1:addObject(cb1_3)
        acArr1:addObject(del1_3)
        local seq1 = CCSequence:create(acArr1)
        local rep1 = CCRepeatForever:create(seq1)
        self.eff1:runAction(rep1)
        self.eff1:setVisible(false)

        self.eff2 = CCNode:create()
        self.bgLayer:addChild(self.eff2)
        local acArr2 = CCArray:create()
        local cb2_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(265,G_SH-180),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=-10})
        end)
        local del2_1 = CCDelayTime:create(0.167)
        local cb2_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(425,G_SH-167),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=5})
        end)
        local del2_2 = CCDelayTime:create(0.163)
        local cb2_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(175,G_SH-185),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
        end)
        local del2_3 = CCDelayTime:create(0.17)
        local cb2_4 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(325,G_SH-140),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del2_4 = CCDelayTime:create(0.17)
        local cb2_5 = CCCallFunc:create(function ()
            G_addOneEff(self.eff2,ccp(214,G_SH-152),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=15})
        end)
        local del2_5 = CCDelayTime:create(2.33)
        
        acArr2:addObject(cb2_1)
        acArr2:addObject(del2_1)
        acArr2:addObject(cb2_2)
        acArr2:addObject(del2_2)
        acArr2:addObject(cb2_3)
        acArr2:addObject(del2_3)
        acArr2:addObject(cb2_4)
        acArr2:addObject(del2_4)
        acArr2:addObject(cb2_5)
        acArr2:addObject(del2_5)
        local seq2 = CCSequence:create(acArr2)
        local rep2 = CCRepeatForever:create(seq2)
        self.eff2:runAction(rep2)
        self.eff2:setVisible(false)

        self.eff3 = CCNode:create()
        self.bgLayer:addChild(self.eff3)
        local acArr3 = CCArray:create()
        local cb3_1 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(206,G_SH-162),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_1 = CCDelayTime:create(0.1)
        local cb3_2 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(495,G_SH-130),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.85,rotation=10})
        end)
        local del3_2 = CCDelayTime:create(0.1)
        local cb3_3 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(360,G_SH-174),10,"acNqctEff6_3_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_3 = CCDelayTime:create(0.1)
        local cb3_4 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(250,G_SH-120),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45})
        end)
        local del3_4 = CCDelayTime:create(0.1)
        local cb3_5 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(326,G_SH-138),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_5 = CCDelayTime:create(0.1)
        local cb3_6 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(433,G_SH-155),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
        end)
        local del3_6 = CCDelayTime:create(0.1)
        local cb3_7 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(158,G_SH-155),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.7})
        end)
        local del3_7 = CCDelayTime:create(0.1)
        local cb3_8 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(488,G_SH-210),10,"acNqctEff6_5_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.4,rotation=10})
        end)
        local del3_8 = CCDelayTime:create(0.1)
        local cb3_9 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(240,G_SH-132),10,"acNqctEff6_1_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=-20})
        end)
        local del3_9 = CCDelayTime:create(0.1)
        local cb3_10 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(410,G_SH-110),10,"acNqctEff6_2_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del3_10 = CCDelayTime:create(0.1)
        local cb3_11 = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(206,G_SH-235),10,"acNqctEff6_4_",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.45,rotation=-10})
        end)
        local del3_11 = CCDelayTime:create(2)
        
        acArr3:addObject(cb3_1)
        acArr3:addObject(del3_1)
        acArr3:addObject(cb3_2)
        acArr3:addObject(del3_2)
        acArr3:addObject(cb3_3)
        acArr3:addObject(del3_3)
        acArr3:addObject(cb3_4)
        acArr3:addObject(del3_4)
        acArr3:addObject(cb3_5)
        acArr3:addObject(del3_5)
        acArr3:addObject(cb3_6)
        acArr3:addObject(del3_6)
        acArr3:addObject(cb3_7)
        acArr3:addObject(del3_7)
        acArr3:addObject(cb3_8)
        acArr3:addObject(del3_8)
        acArr3:addObject(cb3_9)
        acArr3:addObject(del3_9)
        acArr3:addObject(cb3_10)
        acArr3:addObject(del3_10)
        acArr3:addObject(cb3_11)
        acArr3:addObject(del3_11)
        local seq3 = CCSequence:create(acArr3)
        local rep3 = CCRepeatForever:create(seq3)
        self.eff3:runAction(rep3)
        self.eff3:setVisible(false)
    end
    if vo and vo.acCfg and vo.acCfg.version == 8 then
        for i = 1, 3 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v8_banner"..i..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
        end
        self.eff1 = CCNode:create()
        self.eff1:setPosition(0,0)
        self.bgLayer:addChild(self.eff1)
        G_addOneEff(self.eff1,ccp(402,G_SH-199),10,"acNqctEff8_1_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})

        self.eff2 = CCNode:create()
        self.eff2:setPosition(0,0)
        self.bgLayer:addChild(self.eff2)
        G_addOneEff(self.eff2,ccp(310,G_SH-212),10,"acNqctEff8_2_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(self.eff2,ccp(240,G_SH-176),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scaleX=-0.5,scaleY=0.5,rotation=-15,playTb={7,8,9,10,1,2,3,4,5,6}})
        G_addOneEff(self.eff2,ccp(422,G_SH-201),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.3,playTb={3,4,5,6,7,8,9,10,1,2}})
        G_addOneEff(self.eff2,ccp(442,G_SH-158),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75,rotation=-15})

        self.eff3 = CCNode:create()
        self.eff3:setPosition(0,0)
        self.bgLayer:addChild(self.eff3)
        G_addOneEff(self.eff3,ccp(298,G_SH-235),10,"acNqctEff8_3s_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(self.eff3,ccp(440,G_SH-160),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.75,playTb={7,8,9,10,1,2,3,4,5,6}})
        G_addOneEff(self.eff3,ccp(147,G_SH-147),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scaleX=-0.5,scaleY=0.5,rotation=-30,playTb={3,4,5,6,7,8,9,10,1,2}})
        G_addOneEff(self.eff3,ccp(188,G_SH-182),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scaleX=-0.75,scaleY=0.75,rotation=-15,playTb={5,6,7,8,9,10,1,2,3,4}})
        G_addOneEff(self.eff3,ccp(425,G_SH-198),10,"acNqctEff8_hd_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},scale=0.4})
        local del = CCDelayTime:create(1)
        local func = CCCallFunc:create(function ()
            G_addOneEff(self.eff3,ccp(303,G_SH-228),10,"acNqctEff8_3h_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local seq = CCSequence:createWithTwoActions(del,func)
        self.eff3:runAction(seq)
    end
    if vo and vo.acCfg and vo.acCfg.version == 9 then
        for i = 1, 3 do
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v9_banner"..i..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false)
        end
        self.eff1 = CCNode:create()
        self.eff1:setPosition(0,0)
        self.bgLayer:addChild(self.eff1, 1)
        -- 星星特效
        local starPos = {ccp(382, G_SH-267), ccp(238, G_SH-243), ccp(333, G_SH-158), ccp(396, G_SH-330), ccp(257, G_SH-315), ccp(401, G_SH-227), ccp(319, G_SH-264), ccp(218, G_SH-191)}
        local speed1 = 1/30
        local timeCfg = {{10, 15, 5}, {10, 15, 5}, {5, 15, 10}, {5, 15, 10}, {20, 10}, {3, 15, 12}, {8, 15, 7}, {9, 15, 6}}
        local originOpacity = {0.33, 0.67, 0.33, 0.67, 1, 0.8, 0.47, 0.6}
        local opacityCfg = {{1, 0, 0.33}, {0, 1, 0.67}, {0, 1, 0.33}, {1, 0, 0.67}, {0, 1}, {1, 0, 0.8}, {1, 0, 0.47}, {0, 1, 0.6}}
        for i = 1, #starPos, 1 do
            local starSp = G_addSp(self.eff1, starPos[i], "acNqctV9_effStar.png", {anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true, opacity=originOpacity[i]})
            local actionTb = {}
            for ii = 1, #timeCfg[i], 1 do
                table.insert(actionTb, CCFadeTo:create(timeCfg[i][ii]*speed1, 255*opacityCfg[i][ii]))
            end
            starSp:runAction(CCRepeatForever:create(G_getActionSequence(actionTb)))
        end

        self.eff2 = CCNode:create()
        self.eff2:setPosition(0,0)
        self.bgLayer:addChild(self.eff2, 2)
        -- 左侧glow
        local glowL = G_addOneEff(self.eff2,ccp(93,G_SH-194),9,"acNqctV9_effLGlow",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0})
        -- 右侧glow
        local glowR = G_addOneEff(self.eff2,ccp(493,G_SH-204),9,"acNqctV9_effRGlow",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0})

        self.eff3 = CCNode:create()
        self.eff3:setPosition(0,0)
        self.bgLayer:addChild(self.eff3, 3)
        G_addOneEff(self.eff3,ccp(320,G_SH-238),9,"acNqctV9_effRibbon",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0, scale=2.0})
    end

    if vo and vo.acCfg and (vo.acCfg.version == 10 or vo.acCfg.version == 11 or vo.acCfg.version == 12) then -- 简单的几套序列帧的那种
        -- banner
        local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v"..vo.acCfg.version.."_banner.png",ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
        -- 基地皮肤
        local showSkinId = 55
        local skinScale = 1.4
        if vo.acCfg.version == 12 then
            showSkinId = 61
        end
        local skinCfg = baseSkinVoApi:getSkinCfgById(showSkinId)
        local baseIcon = G_addSp(bannerSp, ccp(G_getW(bannerSp)-20, G_getH(bannerSp)/2), skinCfg.pic, {anchorCcp=ccp(1, 0.5), scale=skinScale, childNum=1})
        if skinCfg.id then
            G_getMainBuildAddSkin(skinCfg.id,baseIcon)
            baseIcon:setOpacity(0)
        end

        if showSkinId == 61 then
            baseIcon:setPosition(ccp(G_getW(bannerSp)-10, G_getH(bannerSp)/2+20))
        end

        for i = 1, 3 do
            local picIndex = i
            if vo.acCfg.version == 12 and i == 3 then
                picIndex = 2
            end
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v"..vo.acCfg.version.."_banner"..picIndex..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false) 
        end

        local otherEffPos = {
            v11={{ccp(134, G_SH-155)}, false},
            v12={{ccp(140, G_SH-180)}, true, {GL_SRC_ALPHA,GL_ONE}}
        }
        if otherEffPos["v_"..vo.acCfg.version] then -- 一直展示的特效
            local showInfo = otherEffPos["v_"..vo.acCfg.version]
            G_addOneEff(self.bgLayer, showInfo[1], 9, "acNqctV"..vo.acCfg.version.."_effOther_",{anchorCcp=ccp(0.5,0.5),blendInfo=showInfo[2], startIdx=0, blendInfo=showInfo[3]})
        end

        local effCfg = {
            v10={ -- 2023金秋
                {{pic="acNqctV10_effLV1_", pos=ccp(147, G_SH-262), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, picMaxIndex=9}}, -- 水波
                {{pic="acNqctV10_effLV2_", pos=ccp(250, G_SH-230), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, scaleX=2.0, scaleY=2.0, picMaxIndex=9}}, -- 阳光
                {{pic="acNqctV10_effLV3_", pos=ccp(250, G_SH-220), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, scaleX=2.0, scaleY=2.0, picMaxIndex=9}}, -- 落叶
            },
            v11={ -- 2023啤酒节
                {{pic="acNqctV11_effLV1_", pos=ccp(138, G_SH-230), blendInfo=false, startId=0, picMaxIndex=9}}, -- 啤酒气泡
                {{pic="acNqctV11_effLV2_", pos=ccp(150, G_SH-190), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, picMaxIndex=9}}, -- 星星
                {{pic="acNqctV11_effLV3_", pos=ccp(170, G_SH-227), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, picMaxIndex=9}}, -- 彩带
            },
            v12={ -- 2023冬季活动组
                {{pic="acNqctV12_effLV1_", pos=ccp(140, G_SH-180), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, scaleX=2.0, scaleY=2.0, picMaxIndex=9, timePer=0.1}}, -- 啤酒气泡
                {{pic="acNqctV12_effLV2_", pos=ccp(140, G_SH-180), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, scaleX=2.0, scaleY=2.0, picMaxIndex=9, timePer=0.1}}, -- 星星
                {{pic="acNqctV12_effLV3_", pos=ccp(140, G_SH-180), blendInfo={GL_SRC_ALPHA, GL_ONE}, startId=0, scaleX=2.0, scaleY=2.0, picMaxIndex=9, timePer=0.1}}, -- 彩带
            },
        }

        -- 三种特效
        local effInfo = effCfg["v"..vo.acCfg.version]
        if effInfo then
            for i = 1, 3, 1 do
                self["eff"..i] = CCNode:create()
                self["eff"..i]:setPosition(0,0)
                self.bgLayer:addChild(self["eff"..i], 1)
    
                for k, v in pairs(effInfo[i]) do
                    local timeUnit = v.timePer or 0.1

                    G_addOneEff(self["eff"..i], v.pos, v.picMaxIndex, v.pic,{anchorCcp=ccp(0.5,0.5),blendInfo=v.blendInfo, startIdx=v.startId, scaleX=v.scaleX or 1, scaleY=v.scaleY or 1, delay=timeUnit})
                end
            end
        end
        if vo.acCfg.version == 12 then
            for i = 2, 3, 1 do -- glow
                G_addOneEff(self["eff"..i], ccp(140, G_SH-180), 9, "acNqctV12_effLight_",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA, GL_ONE}, startIdx=0, scaleX=1, scaleY=1})
            end

            -- 烟花
            local fireShowDelay = {0.6, 1.4, 2.2}
            for i = 1, 3, 1 do
                local fireSp = G_addSp(self["eff3"], ccp(140, G_SH-180), "acNqctV12_effFire1_0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                local action1 = G_getImageSequenceAnimate("acNqctV12_effFire"..i.."_", 0, 12, 0.1)
                G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
                
                local timeDelay = fireShowDelay[i]
                local seq = G_getActionSequence({CCDelayTime:create(timeDelay),action1,CCDelayTime:create(4-timeDelay)})
                fireSp:runAction(CCRepeatForever:create(seq))
            end
        end
    end
    if vo.acCfg.version == 13 then
        for i = 1, 3 do
            local picIndex = ""
            self["banner"..i] = G_addSp_noPlist(self.bgLayer, "public/acNqctV3/ac_nqct_v"..vo.acCfg.version.."_banner"..picIndex..".png", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=0, touchNum=4, layerNum=self.layerNum})
            self["banner"..i]:setVisible(false) 
        end
        -- 角色
        G_addSp(self.bgLayer, ccp(G_SW/2, self["banner1"]:getPositionY()-G_getH(self["banner1"])), "ac_nqct_role.png", {anchorCcp=ccp(0.5, 0), childNum=1})
        -- 文本条
        G_addSp(self.bgLayer, ccp(G_SW/2, self["banner1"]:getPositionY()-G_getH(self["banner1"])), "ac_nqct_txt.png", {anchorCcp=ccp(0.5, 0), childNum=2})
    end

    G_addSp(self.bgLayer, ccp(G_SW/2,sy - 300), "acXsnd_textBg21.png", {anchorCcp=ccp(0.5,0),scaleX=(G_SW)/64,opacity=255*0.8})

    -- 涂装展示
    -- local fleetPic = "info_largeMouseTank_s225.png"
    -- local fleetBigSp = CCSprite:createWithSpriteFrameName(fleetPic)
    -- fleetBigSp:setAnchorPoint(ccp(0, 1))
    -- fleetBigSp:setPosition(G_SW/2 - 30 , sy - 40)
    -- fleetBigSp:setScale(0.7)
    -- self.bgLayer:addChild(fleetBigSp, 2)
    -- self.effectPlist = boatSkinVoApi:addSkinEffect(nil,3,fleetBigSp,nil,nil,"s225")

    -- 底图
    --G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, 0), "ac_newYear2021_contentBg.png", CCRect(320,295,1,1), CCSizeMake(G_VisibleSizeWidth , self["banner1"]:getPositionY() - G_getH(self["banner1"])), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 活动时间
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy - 10), "ac_jntt_timeBg.png", CCRect(290,16,1,1), CCSizeMake(G_VisibleSizeWidth - 60 , 33), {anchorCcp=ccp(0.5,1), childNum=3} )
    if vo and vo.acCfg and vo.acCfg.version == 1 then
        G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, G_getH(timebg) / 2), getlocal("activity_timeLabel").." : "..acNqctVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    elseif vo and vo.acCfg and vo.acCfg.version >1 then
        timebg:setOpacity(0)
        local timeLb,timeLb2 = G_addAcTime(timebg, vo.st, vo.acEt, ccp(G_SW/2-30, timebg:getContentSize().height +15), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
        timeLb:setColor(G_textColor)
        timeLb2:setColor(G_textColor)
    end

    local infoKey = "ac_nqct_info"
    local desStr = getlocal("ac_nqct_lb1")
    if self:checkShowWord_GE() == true then
        infoKey = "ac_nqct_info"
        desStr = getlocal("ac_nqct_lb1")
    end

    -- 一行说明
    local descLb = G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, timebg:getPositionY() - G_getH(timebg) - 5), desStr, G_getLS(18,16), G_getW(timebg), {anchorCcp=ccp(0.5, 1), lbType="center", fColor=ccc3(255, 243, 205), childNum = 3})
    descLb:setVisible(false)

    -- i
    local unlockGem = vo.acCfg.unlockGem -- 解锁特别奖励需要花费的钻石数量
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg)+5, G_getH(timebg)/2+5), 6, infoKey, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {unlockGem}}})

    -- 主体内容
    local cellH = sy - 25
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len, {childNum=2})
    self:reachToRecordPoint()
end

-- 控制是否展示德国版本的文字
function acNqctDialog:checkShowWord_GE()
    -- do return false end 
    return G_isGermony()
end

-- 养牛相关的数据（等级、进度、饲养按钮、饲料数量）
function acNqctDialog:tvHandler(cell,idx,cellH)
    local vo = acNqctVoApi:getAcVo()
    local curLv = acNqctVoApi:getCurLv() -- 当前等级
    local curStage = acNqctVoApi:getCurStage() -- 当前阶段
    local rewardCfg = acNqctVoApi:getPropCfg() -- 饲料道具配置
    local propNum = acNqctVoApi:getPropNum() -- 道具数量
    local unlockState = acNqctVoApi:checkSpecialRewawrdUnlock() -- 特别奖励解锁状态
    local unlockState1 = acNqctVoApi:checkSpecialRewawrdUnlock(true) -- 特别奖励解锁状态
    local unlockGem = vo.acCfg.unlockGem -- 解锁特别奖励需要花费的钻石数量
    local hasCommonReward = acNqctVoApi:checkHasAward(1)
    local hasSpecialReward = acNqctVoApi:checkHasAward(2)
    local hasZgReward = acNqctVoApi:checkHasAward(3)
    local fontSize = G_getLS(20,16)
    local totalExp = acNqctVoApi:getTotalExp() -- 总经验值
    -- 牛的形象
    for i = 1, 3 do
        if self["banner"..i] then
            self["banner"..i]:setVisible(curStage == i)
            if self["eff"..i] then
                if vo and vo.acCfg and vo.acCfg.version >= 9 then
                    self["eff"..i]:setVisible(curStage >= i)
                else
                    self["eff"..i]:setVisible(curStage == i)
                end
            end
        end
    end
    local banner = self["banner1"]
    local feedPosY = cellH - G_getH(banner) + 30

    local useNum = 1 -- 单次喂养的数量
    if propNum >= 10 then
        useNum = 10
    end

    -- 喂养按钮
    local function feedFun()
        self.param1 = acNqctVoApi:getTotalExp()
        self.param2 = acNqctVoApi:getCurLv()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if curLv >= acNqctVoApi:getMaxLv() then -- 达到最大等级
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 5, 5), getlocal("alien_tech_level_max_title"), 28)
            do return end
        end
        -- 测试 -- 
        -- local numTb = {2}
        -- local numTb = {1, 2, 5, 1, 3, 3, 4, 2, 1, 1}
        -- self:playNumEff(numTb)
        -- do return end
        -- 测试 -- 

        if propNum <= 0 then -- 道具数量不足
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 5, 5), getlocal("ac_gpsj_lb8", {rewardCfg.name}), 28)
            do return end
        else
            local function callFun(feedNum)
                local function callBack(sData)
                    bagVoApi:useItemNumId(rewardCfg.id,feedNum)
                    ----- 飘数字的一个动画 ----
                    local numTb = {}
                    if sData.e then
                        numTb = sData.e
                    end
                    self:playNumEff(numTb)
                    ----- 飘数字的一个动画 ----

                    self.needReachToRecord = true
                    --self:updateUI()
                end
                -- 喂养接口
                acNqctVoApi:feed(feedNum, callBack)
            end

            callFun(useNum)
        end
    end
    local feedBtn, feedMenu
    local btnStr = getlocal("ac_nqct_lb7", {useNum})
    if self:checkShowWord_GE() == true then
        btnStr = getlocal("ac_nqct_lb7_GE", {useNum})
    end
    if vo and vo.acCfg and vo.acCfg.version <= 4 then
        feedBtn, feedMenu = G_addBtn(cell, self.layerNum, ccp(40, feedPosY), " ", "ac_nqct_v4_feedbtn.png", "ac_nqct_v4_feedbtn.png", feedFun, {anchorCcp=ccp(0, 0.5), touchNum=5, lbTag=100, childNum=2})
    elseif vo and vo.acCfg and vo.acCfg.version == 5 then
        feedBtn, feedMenu = G_addBtn(cell, self.layerNum, ccp(40, feedPosY), " ", "ac_nqct_v5_feedbtn.png", "ac_nqct_v5_feedbtn.png", feedFun, {anchorCcp=ccp(0, 0.5), touchNum=5, lbTag=100, childNum=2})
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        feedBtn, feedMenu = G_addBtn(cell, self.layerNum, ccp(40, feedPosY), " ", "ac_nqct_v5_feedbtn.png", "ac_nqct_v5_feedbtn.png", feedFun, {anchorCcp=ccp(0, 0.5), touchNum=5, lbTag=100, childNum=2})
    elseif vo and vo.acCfg and vo.acCfg.version == 7 then
        feedBtn, feedMenu = G_addBtn(cell, self.layerNum, ccp(40, feedPosY), " ", "ac_nqct_v5_feedbtn.png", "ac_nqct_v5_feedbtn.png", feedFun, {anchorCcp=ccp(0, 0.5), touchNum=5, lbTag=100, childNum=2})
    elseif vo and vo.acCfg and (vo.acCfg.version == 8 or vo.acCfg.version >= 9 )then
        feedBtn, feedMenu = G_addBtn(cell, self.layerNum, ccp(20, feedPosY), " ", "ac_nqct_v"..vo.acCfg.version.."_feedbtn.png", "ac_nqct_v"..vo.acCfg.version.."_feedbtn.png", feedFun, {anchorCcp=ccp(0, 0.5), touchNum=5, lbTag=100, childNum=2})
    end

    if vo and vo.acCfg and vo.acCfg.version == 9 then
        btnStr = getlocal("ac_nqctV9_lb7", {useNum})
    end
    
    local feedLb = tolua.cast(feedBtn:getChildByTag(100),"CCLabelTTF")
    feedLb:setColor(G_ColorBlack)
    feedLb:setString(btnStr)

    -- 饲料数量
    local function backFun()
        self:close()
    end
    local function showRewardSDialog(layerNum,clickCallBack)
        local btnStr,desStr
        btnStr = getlocal("confirm")
        desStr = getlocal("ac_nqct_lb10")
        local function getCallBack()
            if clickCallBack then
                clickCallBack()                
            end
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acNqctRewardSDialog"
        local rewardS=acNqctRewardSDialog:new()
        rewardS:init(getlocal("ac_nqct_lb9"),desStr,btnStr,getCallBack,layerNum)
    end
    local function showSD()
        -- showRewardSDialog(self.layerNum+1,backFun)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        local td = acFhjtbGetDiceSD:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_nqct_lb9"), width = 540, height = 730, dataTb={acType="nqct", wayTb={"jntt","xsnd","nqct","zzjx2"}}}
        td:init(params)
    end
    G_addSp(cell, ccp(feedMenu:getPositionX()-70 + G_getW(feedBtn)/2, feedMenu:getPositionY() + G_getH(feedBtn)/2 + 20), "ac_nqct_v2_numBg.png", {anchorCcp=ccp(0, 0.5)})
    G_addBtn(cell, self.layerNum, ccp(feedMenu:getPositionX()+40 + G_getW(feedBtn)/2, feedMenu:getPositionY() + G_getH(feedBtn)/2 + 20), " ", "ac_nqct_v2_plus.png", "ac_nqct_v2_plus.png", showSD, {anchorCcp=ccp(0, 0.5), touchNum=5, childNum=2})
    local itemIcon = G_addSp(cell, ccp(feedMenu:getPositionX()-35 + G_getW(feedBtn)/2+5, feedMenu:getPositionY() + G_getH(feedBtn)/2 + 20), rewardCfg.pic, {anchorCcp=ccp(1, 0.5), scale = 0.5, childNum=2})
    G_addLb(cell, ccp(itemIcon:getPositionX() + 15, itemIcon:getPositionY()), "x"..FormatNumber(propNum), G_getLS(18,16), {anchorCcp=ccp(0, 0.5), childNum=2})
    
    -- 进度条
    local curLv, nextLv, lvUpNeedTotalExp, leftExp = acNqctVoApi:getCurLv()
    local per = 0
    local str = ""
    if curLv == acNqctVoApi:getMaxLv() then
        per = 1
        str = getlocal("tactical_lvToMax")
    else
        per = totalExp/lvUpNeedTotalExp -- 前面的值是当前总经验值，后面的就是配置的那个值
        str = "("..getlocal("player_photo_schedule", {totalExp, lvUpNeedTotalExp})..")"
    end
    local minPercentage = math.min(per,1)

    local barBeginX = 195
    local barBgStr, barStr = "ac_nqct_barBg2.png","ac_nqct_bar.png"
    if vo and vo.acCfg and vo.acCfg.version >= 9 then
        barBgStr, barStr = "ac_nqctV9_barBg2.png","ac_nqctV9_bar.png"
    end
    AddProgramTimer(cell,ccp(barBeginX + 208,feedPosY),11,12,nil,"ac_nqct_barBg2.png","ac_nqct_bar.png",13,1,1,nil,nil,2)
    local proBar = tolua.cast(cell:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(minPercentage*100)
    self.proBar = proBar

    -- 当前等级
    local lbY = feedPosY + G_getH(proBar)/2 + 5
    local lvLb = G_addLb(cell, ccp(barBeginX, lbY), getlocal("ac_jntt_lb6", {curLv}), fontSize, {anchorCcp=ccp(0, 0), childNum=2})
    -- 经验值
    self.proStr = G_addLb(cell, ccp(lvLb:getPositionX() + G_getW(lvLb) + 20, lvLb:getPositionY()), str, fontSize, {anchorCcp=ccp(0, 0), childNum=2})

    -- 涂装相关
    if vo.acCfg and vo.acCfg.report and vo.acCfg.isReport==1 and vo.acCfg.version~=5 then
        local function logFun(tag,object)
            local report=G_Json.decode(vo.acCfg.report)
            local data={data={report=report},isAttacker=true,isReport=true}
            battleScene:initData(data)
        end
        local playItem = GetButtonItem("common_report_play.png", "common_report_playDown.png", "common_report_playDown.png", logFun)

        playItem:setAnchorPoint(ccp(1, 0))
        local playBtn = CCMenu:createWithItem(playItem)
        playBtn:setPosition(G_SW - 20, lbY + 15)
        playBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        cell:addChild(playBtn, 2)
    end

    -- 标题
    local titlePosY = cellH - G_getH(banner) - 23

    local txtBgStr = "ac_nqct_v3_txtBg.png"
    local txtBgStr1 = "ac_nqct_v3_txtBg1.png"
    local txtBgStr2 = "ac_nqct_v3_txtBg2.png"

    if vo and vo.acCfg and vo.acCfg.version == 5 then
        txtBgStr = "ac_nqct_v5_txtBg.png"
        txtBgStr1 = "ac_nqct_v5_txtBg1.png"
        txtBgStr2 = "ac_nqct_v5_txtBg2.png"
    end
    if vo and vo.acCfg and vo.acCfg.version == 6 then
        txtBgStr = "ac_nqct_v6_txtBg.png"
        txtBgStr1 = "ac_nqct_v6_txtBg1.png"
        txtBgStr2 = "ac_nqct_v6_txtBg2.png"
    end
    if vo and vo.acCfg and (vo.acCfg.version == 7 or vo.acCfg.version == 8 or vo.acCfg.version == 9) then
        txtBgStr = "ac_nqct_v7_txtBg.png"
        txtBgStr1 = "ac_nqct_v7_txtBg1.png"
        txtBgStr2 = "ac_nqct_v7_txtBg2.png"
    end


    -- 普通
    local commonLb = G_addLb(cell, ccp(105, titlePosY), getlocal("normal"), G_getLS(24,20), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local commonBg = G_addSp(cell, ccp(commonLb:getPositionX(), commonLb:getPositionY()), txtBgStr, {anchorCcp=ccp(0.5, 0.5)})
    if hasCommonReward then -- 普通奖励红点
        G_addSp(commonBg, ccp(G_getW(commonBg) + 5, G_getH(commonBg) + 5), "newNumBg.png", {anchorCcp=ccp(1, 1)})
    end

    -- 特别
    local specialLb = G_addLb(cell, ccp(320, titlePosY), getlocal("ac_nqct_lb5"), G_getLS(24,20), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(247, 228, 149)})
    local specialBg = G_addSp(cell, ccp(specialLb:getPositionX(), specialLb:getPositionY()), txtBgStr1, {opacity = 255,anchorCcp=ccp(0.5, 0.5)})
    if hasSpecialReward then -- 特别奖励红点
        G_addSp(specialBg, ccp(G_getW(specialBg) + 5, G_getH(specialBg) + 5), "newNumBg.png", {anchorCcp=ccp(1, 1)})
    end

    -- 特别直购
    if vo and vo.acCfg and vo.acCfg.version >= 3 then
        local specialLb1 = G_addLb(cell, ccp(535, titlePosY), getlocal("ac_nqct_v3_itemTitle"), G_getLS(24,20), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=ccc3(247, 228, 149)})
        local specialBg1 = G_addSp(cell, ccp(specialLb1:getPositionX(), specialLb1:getPositionY()), txtBgStr2, {opacity = 255,anchorCcp=ccp(0.5, 0.5)})
        if hasZgReward then -- 特别奖励红点
            G_addSp(specialBg1, ccp(G_getW(specialBg1) + 5, G_getH(specialBg1) + 5), "newNumBg.png", {anchorCcp=ccp(1, 1)})
        end
    end
    

    -- 解锁按钮
    local btnGStr = "ac_nqct_v4_unlockBtnG.png"
    local btnRStr = "ac_nqct_v4_unlockBtnR.png"

    if vo and vo.acCfg and vo.acCfg.version == 5 then
        btnGStr = "ac_nqct_v5_unlockBtnG.png"
        btnRStr = "ac_nqct_v5_unlockBtnR.png"
    end
    if vo and vo.acCfg and vo.acCfg.version == 6 then
        btnGStr = "ac_nqct_v6_unlockBtnG.png"
        btnRStr = "ac_nqct_v6_unlockBtnR.png"
    end
    if vo and vo.acCfg and (vo.acCfg.version == 7 or vo.acCfg.version == 8 or vo.acCfg.version == 9) then
        btnGStr = "ac_nqct_v7_unlockBtnG.png"
        btnRStr = "ac_nqct_v7_unlockBtnR.png"
    end

    if unlockState == false then
        local function unlockFun()
            local function sure()
                local function callBack()
                    playerVoApi:setGems(playerVoApi:getGems()-unlockGem)
                    self.needReachToRecord = false
                    self:updateUI()
                end
                acNqctVoApi:unlock(callBack)
            end
            G_checkGem(unlockGem,getlocal("ac_nqct_lb6",{unlockGem}),self.layerNum,sure)
        end
        local unlockBtn, unlockMenu = G_addBtn(cell, self.layerNum, ccp(G_SW - 205, specialLb:getPositionY()), " ", btnGStr, btnGStr, unlockFun, {anchorCcp=ccp(1, 0.5), touchNum=5, childNum=2, scale=1})
        -- 按钮上的扫光
        -- local animArr,frame,animation,effSp,actionArr,seq
        -- animArr = CCArray:create()
        -- for kk=1,20 do
        --     frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_nqct_ansg"..kk..".png")
        --     if frame then
        --        animArr:addObject(frame)
        --     end
        -- end
        -- local effSp = CCSprite:createWithSpriteFrameName("ac_nqct_ansg1.png")
        -- effSp:setAnchorPoint(ccp(0.5,0.5))
        -- effSp:setPosition(getCenterPoint(unlockBtn))
        -- unlockBtn:addChild(effSp)

        -- animation=CCAnimation:createWithSpriteFrames(animArr)
        -- animation:setDelayPerUnit(0.07)
        -- actionArr = CCArray:create()
        -- actionArr:addObject(CCAnimate:create(animation))
        -- actionArr:addObject(CCDelayTime:create(1))
        -- seq = CCSequence:create(actionArr)
        -- effSp:runAction(CCRepeatForever:create(seq))
        -- G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

        -- 钻石图标
        G_addSp(unlockBtn, ccp(G_getW(unlockBtn)/2-1, G_getH(unlockBtn)/2-10), "IconGold.png", {anchorCcp=ccp(1, 0.5), scale=0.8})
        -- 钻石数量
        G_addLb(unlockBtn, ccp(G_getW(unlockBtn)/2+1, G_getH(unlockBtn)/2-10), unlockGem, fontSize, {anchorCcp=ccp(0, 0.5), scale=0.8})

        G_addLb(unlockBtn, ccp(G_getW(unlockBtn)/2, G_getH(unlockBtn)/2+10), getlocal("skill_lock_btn2"), fontSize, {anchorCcp=ccp(0.5, 0.5), scale=0.8})
    end

    -- 解锁按钮2
    if unlockState1 == false then
        local discountTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum
        if vo.acCfg.unlockCharge >= 7 then
            moneyNum=discountTb[vo.acCfg.unlockCharge].rmb
        else
            moneyNum=G_getMoney_ac(vo.acCfg.unlockCharge)
        end
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local function unlockFun()
            local parStr=(zgmatchCfg.nqct+vo.acCfg.unlockCharge-1).."_1"
            --G_goZeroPay(vo.acCfg.unlockCharge,parStr,self.layerNum)
            if vo.acCfg.unlockCharge >= 7 then
                vipVoApi:gotoRecharge_forZeroPay(vo.acCfg.unlockCharge, parStr)
            else
                G_goZeroPay(vo.acCfg.unlockCharge,parStr,self.layerNum)
            end
            G_closeAllCommonDialog()
        end
        local unlockBtn, unlockMenu = G_addBtn(cell, self.layerNum, ccp(G_SW - 5, specialLb:getPositionY()), " ", btnRStr, btnRStr, unlockFun, {anchorCcp=ccp(1, 0.5), touchNum=5, childNum=2, scale=1})

        -- 钻石数量
        G_addLb(unlockBtn, ccp(G_getW(unlockBtn)/2, G_getH(unlockBtn)/2-10), mType.." "..moneyNum, fontSize, {anchorCcp=ccp(0.5, 0.5), scale=0.8})

        G_addLb(unlockBtn, ccp(G_getW(unlockBtn)/2, G_getH(unlockBtn)/2+10), getlocal("skill_lock_btn2"), fontSize, {anchorCcp=ccp(0.5, 0.5), scale=0.8})
    end

    -- 等级奖励TV
    local tvH2 = titlePosY - 27
    local cellH2 = 90
    self.tvH2 = tvH2
    self.cellH2 = cellH2
    self.rewardListCfg = acNqctVoApi:getLvRewardCfg()

    local function callBack(...)
        return self:tvHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth, tvH2),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0, 0))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    cell:addChild(tv)
    self.tv2=tv
    
    local function nilFunc()
    end
    G_addScale9Sp(cell, ccp(G_SW/2, titlePosY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 60), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=nilFunc, layerNum=self.layerNum, touchNum=4} )
end

function acNqctDialog:tvHandler2(handler,fn,idx,cel)
    local cellH = self.cellH2
    if fn=="numberOfCellsInTableView" then
        return #self.rewardListCfg
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth, cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local curL = acNqctVoApi:getCurLv()<1 and 1 or acNqctVoApi:getCurLv()
        if self.initFlag == true or (idx >= curL-1 and idx<= curL + 5) or (acNqctVoApi:getCurLv() >= (acNqctVoApi:getMaxLv() - 7) and idx >= (acNqctVoApi:getMaxLv() - 8)) then
            self:initCell(cell, idx, cellH)
        else
            local function delayshow()
                self:initCell(cell, idx, cellH)
            end
            local dly=CCDelayTime:create((idx+1)*0.1)
            local callFunc=CCCallFunc:create(delayshow)
            local seq=CCSequence:createWithTwoActions(dly,callFunc)
            cell:runAction(seq)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acNqctDialog:initCell(cell,idx,cellH)
    local rewardIndex = idx + 1
    local rewardCfg = self.rewardListCfg[rewardIndex]
    local commonAwardState = acNqctVoApi:getAwardState(rewardIndex, 1)
    local specialAwardState = acNqctVoApi:getAwardState(rewardIndex, 2)
    local specialAwardState2 = acNqctVoApi:getAwardState(rewardIndex, 3)

    local curLv = acNqctVoApi:getCurLv()
    local itemW = 60 --v3为60 2段奖励为80

    -- cell背景
    local vo = acNqctVoApi:getAcVo()

    local cellBg
    local cellBg2
    local cellBg3
    if vo and vo.acCfg and vo.acCfg.version <= 4 then
        cellBg = G_addSp(cell, ccp(10,cellH), "ac_nqct_v4_awardBg.png", {anchorCcp=ccp(0,1), childNum=2})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg2 = G_addSp(cell, ccp(10+5+G_getW(cellBg),cellH), "ac_nqct_v4_awardBg2.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg3 = G_addSp(cell, ccp(10+5+G_getW(cellBg)+5+G_getW(cellBg2),cellH), "ac_nqct_v4_awardBg3.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 5 then
        cellBg = G_addSp(cell, ccp(10,cellH), "ac_nqct_v5_awardBg.png", {anchorCcp=ccp(0,1), childNum=2})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg2 = G_addSp(cell, ccp(10+5+G_getW(cellBg),cellH), "ac_nqct_v5_awardBg2.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg3 = G_addSp(cell, ccp(10+5+G_getW(cellBg)+5+G_getW(cellBg2),cellH), "ac_nqct_v5_awardBg3.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
    elseif vo and vo.acCfg and vo.acCfg.version == 6 then
        cellBg = G_addSp(cell, ccp(10,cellH), "ac_nqct_v6_awardBg.png", {anchorCcp=ccp(0,1), childNum=2})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg2 = G_addSp(cell, ccp(10+5+G_getW(cellBg),cellH), "ac_nqct_v6_awardBg2.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg3 = G_addSp(cell, ccp(10+5+G_getW(cellBg)+5+G_getW(cellBg2),cellH), "ac_nqct_v6_awardBg3.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
    elseif vo and vo.acCfg and (vo.acCfg.version == 7 or vo.acCfg.version == 8 or vo.acCfg.version >= 9) then
        cellBg = G_addSp(cell, ccp(10,cellH), "ac_nqct_v7_awardBg.png", {anchorCcp=ccp(0,1), childNum=2})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg2 = G_addSp(cell, ccp(10+5+G_getW(cellBg),cellH), "ac_nqct_v7_awardBg2.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
        cellBg3 = G_addSp(cell, ccp(10+5+G_getW(cellBg)+5+G_getW(cellBg2),cellH), "ac_nqct_v7_awardBg3.png", {anchorCcp=ccp(0,1), childNum=1})--G_addSp_noPlist(cell, "ac_nqct_v2_awardBg.png", ccp(10,cellH), {anchorCcp=ccp(0,1), childNum=1})
    end

    
    -- 等级文字下面的背景
    local bgStr = "ac_nqct_v8_lvBg.png"
    if rewardCfg.lv == curLv then
        bgStr = "ac_nqct_v8_curLvBg.png"
    end
    local lvBg = G_addSp(cellBg, ccp(10, G_getH(cellBg)/2), bgStr, {anchorCcp=ccp(0, 0.5)})

    -- 等级lb
    G_addLb(lvBg, getCenterPoint(lvBg), getlocal("ac_ryml_lb2", {rewardCfg.lv}), G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5)})

    local function requestCallBack()
        self.needReachToRecord = false
        self:updateUI()
    end
    local function clickItemIcon(parm)
        if self.tv2 and self.tv2:getScrollEnable() == true and self.tv2:getIsScrolled() == false then
            PlayEffect(audioCfg.mouseClick)
            local rewardType = parm[2]
            if rewardType == 2 and specialAwardState == 3 then -- 特别奖励没解锁点的时候只弹奖励信息
            elseif rewardType == 3 and specialAwardState2 == 3 then -- 特别奖励没解锁点的时候只弹奖励信息
            else
                local itemIndex = parm[1]
                if (commonAwardState == 1 or specialAwardState == 1 or specialAwardState2 == 1) and itemIndex then
                    acNqctVoApi:reward(itemIndex, requestCallBack)
                end
            end
            return true
        else
            return false
        end
    end

    local itemPosY = G_getH(cellBg)/2
    local commonRwardTb = FormatItem(rewardCfg.freeReward, nil, true)
    local awardCanTouch1 = false
    if commonAwardState == 0 or commonAwardState == 2 then
        awardCanTouch1 = true
    end

    local specialRwardTb = FormatItem(rewardCfg.gemReward, nil, true)
    local awardCanTouch2 = false
    if specialAwardState == 0 or specialAwardState == 2 or specialAwardState == 3 then
        awardCanTouch2 = true
    end

    local specialRwardTb2 = FormatItem(rewardCfg.chargeReward, nil, true)
    local awardCanTouch3 = false
    if specialAwardState2 == 0 or specialAwardState2 == 2 or specialAwardState2 == 3 then
        awardCanTouch3 = true
    end

    -- 普通奖励 0 等级不够 1 等级够可领取 2 已经领取
    local freeRewardBeginX = 55
    for k1, v1 in pairs(commonRwardTb) do -- 基础奖励
        local icon,iconScale
        icon,iconScale=G_getItemIcon(v1,itemW,awardCanTouch1,self.layerNum,clickItemIcon,nil,nil,nil,{rewardIndex, 1})
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(freeRewardBeginX + (k1 - 1) * (itemW + 5), itemPosY)
        if v1.type=="p" and awardCanTouch1 then
            G_showPropDetail2(v1.key,icon,nil,nil,self.layerNum,nil,-326)
        end

        cellBg:addChild(icon)
        
        local numLb=GetTTFLabel("x"..FormatNumber(v1.num),16/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb, 1)
        -- 奖励显示状态处理 已领取 可领取 普通状态
        if commonAwardState == 2 then
            -- local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
            -- G_addLb(maskSp, getCenterPoint(maskSp), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
            G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "ac_nqct_got.png", {anchorCcp=ccp(1, 1), scale = 1/iconScale})
        end
        if commonAwardState == 1 then
            G_addRectFlicker(icon, 0.9*1/iconScale, 0.9*1/iconScale)
        else
            G_removeFlicker(icon)
        end
    end

    -- 特别奖励 0 等级不够 1 等级够可领取 2 已经领取 3 特别奖励没解锁
    local specialRewardBeginX = cellBg2:getPositionX()+(G_getW(cellBg2) - (itemW + 10)*#specialRwardTb + 10)/2-5
    for k2, v2 in pairs(specialRwardTb) do -- 基础奖励
        local icon,iconScale
        icon,iconScale=G_getItemIcon(v2,itemW,awardCanTouch2,self.layerNum,clickItemIcon,nil,nil,nil,{rewardIndex, 2})
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(specialRewardBeginX + (k2 - 1) * (itemW + 10), itemPosY)
        if v2.type=="p" and awardCanTouch2 then
            G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum,nil,-326)
        end

        cellBg:addChild(icon)
        
        local numLb=GetTTFLabel("x"..FormatNumber(v2.num),16/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb, 1)
        -- 奖励显示状态处理 已领取 可领取 普通状态 没解锁
        if specialAwardState == 2 then
            -- local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
            -- G_addLb(maskSp, getCenterPoint(maskSp), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
            G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "ac_nqct_got.png", {anchorCcp=ccp(1, 1), scale = 1/iconScale})
        elseif specialAwardState == 3 then
            local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
            G_addSp(maskSp, getCenterPoint(maskSp), "ai_lock.png", {anchorCcp=ccp(0.5, 0.5), scale=0.6})
        end
        if specialAwardState == 1 then
            G_addRectFlicker(icon, 0.9*1/iconScale, 0.9*1/iconScale)
        else
            G_removeFlicker(icon)
        end
    end

    local specialRewardBeginX = 455
    for k2, v2 in pairs(specialRwardTb2) do -- 基础奖励
        local icon,iconScale
        icon,iconScale=G_getItemIcon(v2,itemW,awardCanTouch3,self.layerNum,clickItemIcon,nil,nil,nil,{rewardIndex, 3})
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(specialRewardBeginX + (k2 - 1) * (itemW + 20), itemPosY)
        if v2.type=="p" and awardCanTouch3 then
            G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum,nil,-326)
        end

        cellBg:addChild(icon)
        
        local numLb=GetTTFLabel("x"..FormatNumber(v2.num),16/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb, 1)
        -- 奖励显示状态处理 已领取 可领取 普通状态 没解锁
        if specialAwardState2 == 2 then
            -- local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
            -- G_addLb(maskSp, getCenterPoint(maskSp), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
            G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "ac_nqct_got.png", {anchorCcp=ccp(1, 1), scale = 1/iconScale})
        elseif specialAwardState2 == 3 then
            local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
            G_addSp(maskSp, getCenterPoint(maskSp), "ai_lock.png", {anchorCcp=ccp(0.5, 0.5), scale=0.6})
        end
        if specialAwardState2 == 1 then
            G_addRectFlicker(icon, 0.9*1/iconScale, 0.9*1/iconScale)
        else
            G_removeFlicker(icon)
        end
    end
end

function acNqctDialog:reachToRecordPoint()
    if self.tv2 ~= nil then
        local curLv = acNqctVoApi:getCurLv()
        local maxLv = acNqctVoApi:getMaxLv()
        local per = curLv/maxLv -- 进度
        local totalHeight = maxLv * self.cellH2 -- 总高度

        local recordPoint = self.tv2:getRecordPoint()
        recordPoint.y = - totalHeight * (1 - per) + (self.tvH2 - self.cellH2)
        local leftPer = self.tvH2/totalHeight
        if per >= (1 - leftPer) then
            recordPoint.y = 0
        elseif per <= 1/maxLv then
            recordPoint.y = - totalHeight + self.tvH2
        end
        self.tv2:recoverToRecordPoint(recordPoint)

    end
end

-- 飘字的小动画
function acNqctDialog:playNumEff(numTb)
    if self.numEffLayer then
        do return end
    end
    local showNum = SizeOfTable(numTb)
    local numSpTb = {}

    local function clickRewardLayer()
        if self.numEffLayer then
            self.numEffLayer:removeFromParentAndCleanup(true)
            self.numEffLayer = nil
            self:updateUI()
        end
    end
    self.showRewardEndFlag = false
    self.numEffLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.numEffLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.numEffLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.numEffLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    self.numEffLayer:setOpacity(0)
    self.numEffLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    self.bgLayer:addChild(self.numEffLayer, 100)

    for k, v in pairs(numTb) do
        local numBg = G_addScale9Sp(self.numEffLayer, ccp(290, G_SH-170), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})
        local valueSpY = G_getH(numBg)/2
        local numStr = getlocal("ac_nqct_lb8",{v})
        if self:checkShowWord_GE() == true then
            numStr = getlocal("ac_nqct_lb8_GE",{v})
        end
        G_addLb(numBg, ccp(-60, valueSpY), numStr, 32, {anchorCcp=ccp(0, 0.5),fColor=ccc3(255, 253, 95)})--,fColor=ccc3(190, 173, 170)

        local numBg2 = G_addScale9Sp(self.numEffLayer, ccp(320, G_SH-170), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(200, 40), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})

        if v > 1 then
            local scaleValue = 1.5
            local num = v
            local spPic = "ac_nqct_num_"
            local len = string.len(num)
            local xSp = G_addSp(numBg2, ccp(0,valueSpY), spPic.."10.png", {anchorCcp=ccp(0, 0.5)}) -- "x"
            local sx = xSp:getPositionX() + G_getW(xSp)
            for i=1,len do
                local picStr=spPic..string.sub(num, i, i)..".png"
                local sp2=G_addSp(numBg2, ccp(sx,valueSpY), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
            end

            -- 暴击俩字
            G_addLb(numBg2, ccp(0, G_getH(numBg)), getlocal("sample_skill_name_103"), 16, {anchorCcp=ccp(0.5, 0), fColor=G_strongWarningColor})
        end

        numBg:setScale(1)
        numBg:setVisible(false)
        numBg2:setScale(0.5)
        numBg2:setVisible(false)
        table.insert(numSpTb, {sp = numBg, sp1 = numBg2, num = v})
    end

    local function numHandler()
        local vo=acNqctVoApi:getAcVo()
        local delayTmp = 0
        local time1, time2, time3 = 0.13, 0.12, 0.3
        for k, v in pairs(numSpTb) do
            local acList1, acList2
            local numDelayTime = CCDelayTime:create(delayTmp)

            local iconScale1 = CCScaleTo:create(time1 + time2, 0.5)
            local delay = CCDelayTime:create(time3)
            local iconScale2 = CCScaleTo:create(time2, 1)
            local iconScale3 = CCScaleTo:create(time1, 1.5)
            local function clean1()
                if v.sp then
                    v.sp:removeFromParentAndCleanup(true)
                    v.sp = nil
                end
            end
            local function clean2()
                if v.sp1 then
                    v.sp1:removeFromParentAndCleanup(true)
                    v.sp1 = nil
                end
            end
            local function show()

                self.param1 = self.param1 + v.num
                if self.param2 == 25 then
                    self.param2 = 24
                end
                local proPer = self.param1/vo.acCfg.lvRewardList[self.param2+1].exp
                if proPer > 1 then
                    proPer = 1
                end
                local str = ""
                if self.param2 == acNqctVoApi:getMaxLv() then
                    str = getlocal("tactical_lvToMax")
                else
                    str = "("..getlocal("player_photo_schedule", {self.param1, vo.acCfg.lvRewardList[self.param2+1].exp})..")"
                end
                self.proStr:setString(str)
                self.proBar:setPercentage(proPer*100)
                if proPer == 1 and self.param2 < 25 then
                    self.param2 = self.param2 + 1
                end

                if v.sp then
                   v.sp:setVisible(true)
                end
            end
            local function show2()
                if v.sp1 then
                   v.sp1:setVisible(true)
                end
            end
            local showFunc = CCCallFunc:create(show)
            local showFunc2 = CCCallFunc:create(show2)
            local cleanFunc = CCCallFunc:create(clean1)
            local cleanFunc2 = CCCallFunc:create(clean2)

            acList1 = {numDelayTime, showFunc, iconScale1, delay, cleanFunc}
            acList2 = {numDelayTime, showFunc2, iconScale3, iconScale2, delay, cleanFunc2}
            if k == showNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                    clickRewardLayer()
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList2, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList1)
            v.sp:runAction(iconSeq)

            local iconSeq2 = G_getActionSequence(acList2)
            v.sp1:runAction(iconSeq2)

            delayTmp = delayTmp + (time1 + time2) + time3
        end
    end
    local numFunc = CCCallFunc:create(numHandler)
    local numSeq = G_getActionSequence({numFunc})
    self.numEffLayer:runAction(numSeq)
end

function acNqctDialog:hideMainUI()
end

function acNqctDialog:updateUI()
    if self.refreshCallFunc then
        self.refreshCallFunc()
    end
    if self:checkCanRefresh() == true then
        local recordPoint = self.tv2:getRecordPoint()
        if self.tv then 
            self.tv:reloadData()
        end
        if self.needReachToRecord == true then
            self:reachToRecordPoint()
        else
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    end
end

function acNqctDialog:dispose()
    G_rp("public/acNqctV2/acNqctV2")
    G_rp("public/acNqctV3/acNqctV3")
    G_rp("public/acNqctV3/acNqctV5Eff")
    -- G_rp("public/acNqctV3/acNqctV8Eff")
    -- G_rp("public/acNqctV3/acNqctV9Eff")
    -- G_ap("public/acNqctV3/acNqctV10Eff")
    G_ap("public/acNqctV3/acNqctV12Eff")

    G_rp("public/newYearImages_2021/newYearImages_2021",1)
    G_rp("public/newYearImages_2021/newYearImages2_2021",1)
    spriteController:removePlist("public/acWyjz/acWyjz4.plist")
    spriteController:removeTexture("public/acWyjz/acWyjz4.pvr.ccz")

    if self.effectPlist then
        spriteController:removePlist(self.effectPlist.plist)
        spriteController:removeTexture(self.effectPlist.png)
        self.effectPlist = nil
    end
    if self.fleetPlist then
        spriteController:removePlist(self.fleetPlist.plist)
        spriteController:removeTexture(self.fleetPlist.png)
        self.fleetPlist = nil        
    end

    for i = 1, 4 do
        if self["banner"..i] then
            self["banner"..i] = nil
        end
    end
    self.initFlag = nil

    self.layerNum = nil
    self.tvH2 = nil
    self.cellH2 = nil
    self.rewardListCfg = nil
    self.needReachToRecord = nil
    self.tv = nil
    self.tv2 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
