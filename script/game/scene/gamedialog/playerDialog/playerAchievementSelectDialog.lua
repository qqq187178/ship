--成就徽章的总览面板
playerAchievementSelectDialog=commonDialog:new()

function playerAchievementSelectDialog:new(callBack)
	local nc={
        avtLayer=nil,
	}
	setmetatable(nc,self)
	self.__index=self

    self.six=0
    self.callBack=callBack
    return nc
end

function playerAchievementSelectDialog:tvHandler2(cell,idx,cellH)
    local sy=self.tvH2-20
    local attBgSp=G_addScale9Sp(cell, ccp(15, sy-200), "aum_inherit_attBg.png", CCRect(0, 50, 300, 5), CCSizeMake(300, 320), {anchorCcp=ccp(0,1)} )
    G_addLb(attBgSp, ccp(G_getW(attBgSp)*0.5, G_getH(attBgSp)-15), getlocal("achievement_lb11"), G_getLS(18,14), {anchorCcp=ccp(0.5,0.5)})
    
    
    local attBgSp2=G_addScale9Sp(cell, ccp(G_SW-15, sy-200), "aum_inherit_attBg.png", CCRect(0, 50, 300, 5), CCSizeMake(300, 350), {anchorCcp=ccp(1,1)} )
    G_addLb(attBgSp2, ccp(G_getW(attBgSp2)*0.5, G_getH(attBgSp2)-15), getlocal("achievement_lb12"), G_getLS(18,14), {anchorCcp=ccp(0.5,0.5)})

    local function getStr(k, v)
        local key=getlocal("superEquip_attUp_"..k)
        if k=="dmg" or k=="accuracy" or k=="crit" or k=="maxhp" or k=="evade" or k=="anticrit" or k=="decritDmg" or k=="critDmg" then
            return getlocal("achievement_lb3",{key, v*100}).."%"
        else
            return getlocal("achievement_lb3",{key, v})
        end
    end

    local ty=G_getH(attBgSp)-30

    for i=1,5 do
        ty=ty-43
        G_addScale9Sp(attBgSp, ccp(5, ty), "ac_common_bkg.png", CCRect(2,2,1,1), CCSizeMake(280, 35), {anchorCcp=ccp(0,0.5)} )
        G_addScale9Sp(attBgSp2, ccp(5, ty+30), "ac_common_bkg.png", CCRect(2,2,1,1), CCSizeMake(280, 35), {anchorCcp=ccp(0,0.5)} )
    end
    ty=G_getH(attBgSp)-30
    
    local curCfg,pic=achievementSelectVoApi:getCurCJInfo()
    if curCfg then
        local curCfg,pic,name=achievementSelectVoApi:getHZInfo(curCfg.mid)
        local cjSp=G_addSp(cell, ccp(50, sy), pic, {scale=1.2, anchorCcp=ccp(0,1)})
        achievementSelectVoApi:addEffSp(cjSp, curCfg.mid)
        G_addWrapLb(cell, ccp(20, sy-160), getlocal(name), G_getLS(20,16), 210, {anchorCcp=ccp(0,0.5), lbType="center"})

        for k,v in pairs(curCfg.attr) do
            ty=ty-43
            G_addLb(attBgSp, ccp(10, ty), getStr(k,v), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
        end
    end

    if self.six>0 then
        ty=G_getH(attBgSp2)-30
        local mid=achievementSelectVoApi:getMidByIdx(self.six)
        local selCfg,pic,name=achievementSelectVoApi:getHZInfo(mid)
        local cjSp=G_addSp(cell, ccp(G_SW-50, sy), pic, {scale=1.2, anchorCcp=ccp(1,1)})
        achievementSelectVoApi:addEffSp(cjSp, selCfg.mid)
        G_addWrapLb(cell, ccp(G_SW-20, sy-160), getlocal(name), G_getLS(20,16), 210, {anchorCcp=ccp(1,0.5), lbType="center"})

        for k,v in pairs(selCfg.attr) do
            ty=ty-43
            G_addLb(attBgSp2, ccp(10, ty), getStr(k,v), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
        end
    end

    return bgHeight
end

function playerAchievementSelectDialog:initTableView()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/armyUniform/armyUniformImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/platWar/platWarImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achzdl.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglx.plist")

    self.panelLineBg:setVisible(false)

    -- local upBackSprie=G_addScale9Sp(self.bgLayer, ccp(15, G_SH-82), "avt_infoBg.png", CCRect(79, 43, 1, 1), CCSizeMake(G_SW-30, 320), {anchorCcp=ccp(0,1), opacity=0} )
    -- local bgWidth,bgHeight=G_getW(upBackSprie),G_getH(upBackSprie)

    
    local topBkg=G_addSp_noPlist(self.bgLayer, "public/avtImageSelectbkg.jpg", ccp(G_SW*0.5, G_SH-82), {anchorCcp=ccp(0.5,1)})
    self:playArrow(topBkg, G_getW(topBkg)*0.5-30, G_getH(topBkg)*0.5)
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5,0)})

    -- tv2
    self.tvH2=500
    self.tvLen2=1
    local function callFun11(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun22(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(self.bgLayer, ccp(0,G_SH-self.tvH2-82), nil, CCSizeMake(G_SW, self.tvH2), callFun11, callFun22, self.tvH2, 1)

    -- local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img1.png", CCRect(168, 50, 10, 10),function () end)
    -- bkg:setContentSize(CCSizeMake(G_SW-20, G_SH-self.tvH2-90-110))
    -- bkg:setAnchorPoint(ccp(0,0))
    -- bkg:setPosition(10,80)
    -- self.bgLayer:addChild(bkg)

    -- local titleLb=GetTTFLabel(getlocal("achievement_lb10"),G_getLS(20,18))
    -- titleLb:setAnchorPoint(ccp(0.5,0.5))
    -- titleLb:setPosition(G_getW(bkg)*0.5,G_getH(bkg)-15)
    -- bkg:addChild(titleLb,2)

    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp1:setAnchorPoint(ccp(0.5,0))
    lineSp1:setPosition(G_SW*0.5,G_SH-self.tvH2-130)
    self.bgLayer:addChild(lineSp1)

    -- tv
    self.tvW=G_SW
    self.tvH=160
    self.tvLen=math.ceil(SizeOfTable(achievementSelectVoApi:getCJList())/4)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,80), self.layerNum, CCSizeMake(self.tvW, G_SH-self.tvH2-250), callFun, callFun2, self.tvH, self.tvLen, {childNum=3})

    local function gotoFun()
        local auId=achievementVoApi:getCJData().au
        local mid=achievementSelectVoApi:getMidByIdx(self.six)
        if mid==auId then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyuniform_tips3"),30)
            do return end
        elseif self.six<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyuniform_tips2"),30)
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                achievementVoApi:updateData(sData.data)
                if self.callBack then
                    self.callBack()
                end
                self:close()
            end
        end
        local selCfg,pic=achievementSelectVoApi:getInfoByIdx(self.six)
        socketHelper:achievement_medal(3, selCfg.mid, requestCallBack)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 20), getlocal("aiTroops_lb26"), "ac_common_btn17.png", "ac_common_btn18.png", gotoFun, {anchorCcp=ccp(0.5,0)})
end

function playerAchievementSelectDialog:playArrow(parent, sx, sy)
    self.mvTb={}
    local startX=sx
    for i=1,3 do
        self.mvTb[i]={}
        local sp1=CCSprite:createWithSpriteFrameName("accessoryArrow1.png")
        sp1:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp1)
        self.mvTb[i][1]=sp1
        local sp2=CCSprite:createWithSpriteFrameName("accessoryArrow2.png")
        sp2:setOpacity(0)
        sp2:setPosition(startX + (i - 1)*36,sy)
        parent:addChild(sp2)
        self.mvTb[i][2]=sp2
    end
    self.actionSp=0
    local function onActionEnd()
        self.actionSp=self.actionSp + 1
        if(self.actionSp>3)then
            self.actionSp=1
        end
        local fadeOut=CCFadeOut:create(0.5)
        local delay=CCDelayTime:create(0.5)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeIn:create(0.5)
        local acArr2=CCArray:create()
        acArr2:addObject(fadeIn)
        acArr2:addObject(delay)
        acArr2:addObject(fadeOut)
        local seq2=CCSequence:create(acArr2)
        self.mvTb[self.actionSp][2]:runAction(seq2)
        local acArr=CCArray:create()
        acArr:addObject(fadeOut)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        self.mvTb[self.actionSp][1]:runAction(seq)
    end
    onActionEnd()
end

function playerAchievementSelectDialog:tvHandler(cell,idx,cellH)
    local auId=achievementVoApi:getCJData().au
    local cfg=achievementSelectVoApi:getCJList()

    local cfg1=cfg[idx*4+1]
    local cfg2=cfg[idx*4+2]
    local cfg3=cfg[idx*4+3]
    local cfg4=cfg[idx*4+4]
    local cfgTb={{cfg1,0.15}, {cfg2,0.39}, {cfg3,0.63}, {cfg4,0.85}}

    local function clkFun(a,b,six)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local mid=achievementSelectVoApi:getMidByIdx(six)
            if mid==auId then
                do return end
            end
            self.six=six
            self:updateUI()
        end
    end
    for i=1,4 do
        local cfg=cfgTb[i][1]
        local mx=cfgTb[i][2]


        local six=idx*4+i
        if cfg then
            local mid=achievementSelectVoApi:getMidByIdx(six)
            local bkg=G_addSp(cell, ccp(self.tvW*mx, 60), "platWar_troopBg.png", {anchorCcp=ccp(0.5,0)} )
            local bkgW=G_getW(bkg)
            local bkgH=G_getH(bkg)
            local sp=G_addSp(bkg, ccp(bkgW*0.5, bkgH*0.5), achievementSelectVoApi:getIcon(cfg.mid), {layerNum=self.layerNum, touchNum=2, callFun=clkFun, anchorCcp=ccp(0.5,0.5), tag=six})
            sp:setScale(bkgW/G_getW(sp))
            achievementSelectVoApi:addEffSp(sp, cfg.mid)

            G_addWrapLb(cell, ccp(self.tvW*mx-60, 30), getlocal(cfg.name), G_getLS(20,16), 120, {anchorCcp=ccp(0,0.5)})

            if mid==auId then
                G_addLb(bkg, ccp(bkgW-2,2), getlocal("armyuniform_lb1"), G_getLS(20,16), {anchorCcp=ccp(1,0)})
            end
        end
    end
end

function playerAchievementSelectDialog:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.tv2 then
        self.tv2:reloadData()
    end
end

function playerAchievementSelectDialog:dispose()
    if self.avtLayer and self.avtLayer.dispose then
        self.avtLayer:dispose()
        self.avtLayer=nil
    end
end