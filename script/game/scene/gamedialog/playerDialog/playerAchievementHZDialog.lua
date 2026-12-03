--成就徽章的总览面板
playerAchievementHZDialog=commonDialog:new()

function playerAchievementHZDialog:new(callback)
	local nc={
        avtLayer=nil,
	}
	setmetatable(nc,self)
	self.__index=self

    self.callback=callback

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/platWar/platWarImage.plist")
    spriteController:addTexture("public/platWar/platWarImage.pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglx.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
	return nc
end

function playerAchievementHZDialog:tvHandler2(cell,idx,cellH)
    local upBackSprie=cell
    local bgWidth,bgHeight=self.tvW2,self.tvH2
    local info=achievementVoApi:getCJData()
    local tb,curCfg=achievementVoApi:getCJTb()
    local curMid=curCfg.mid
    local nextMid="m"..tostring(tonumber(string.sub(curMid, 2))+1)
    local nextCfg=achievementVoApi:getAchievementCfg().medalList[nextMid]
    local maxNum=nextCfg and nextCfg.score or -1
    local curNum=info.s

    local sx=bgWidth*0.4
    local sy=bgHeight-20
    local canLv=curNum>=maxNum
    if maxNum==-1 then
        canLv=false
    end

    local function levelUpFun()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                achievementVoApi:updateData(sData.data)
                if self.callback then
                    self.callback()
                end
                self:showSuccess()
                self:updateUI()
            end
        end
        if canLv==true then
            socketHelper:achievement_medal(1, nextMid, requestCallBack)
        end
    end
    local pic=achievementVoApi:getCJIcon()
    local cjSp=G_addSp(upBackSprie, ccp(50, sy-20), pic, {layerNum=self.layerNum+1, touchNum=5, callFun=levelUpFun, scale=1.2, anchorCcp=ccp(0,1)})
    achievementVoApi:addEffSp(cjSp)

    if canLv==true then
        G_addSp(cjSp, ccp(G_getW(cjSp), G_getH(cjSp)), "IconTip.png", {anchorCcp=ccp(1,1)})
    end

    G_addLb(upBackSprie, ccp(sx, sy), getlocal("achievement_lb2"), G_getLS(20,16), {anchorCcp=ccp(0,1), fColor=G_ColorEquipBlue})

    local function getStr(k, v)
        local key=getlocal("superEquip_attUp_"..k)
        if k=="dmg" or k=="accuracy" or k=="crit" then
            return getlocal("achievement_lb3",{key, v*100}).."%"
        else
            return getlocal("achievement_lb3",{key, v})
        end
    end

    for k,v in pairs(curCfg.attr) do
        sy=sy-25
        G_addLb(upBackSprie, ccp(sx, sy), getStr(k,v), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    end

    -- pro
    local proW=380
    self.bkgSp2,self.proSp2=G_addPro(upBackSprie, ccp((bgWidth-proW)*0.5,80), "avt_pro.png", "avt_proBkg.png", math.min(curNum, maxNum), maxNum, {anchorCcp=ccp(0,1)})

    local proStr=getlocal("achievement_lb6",{curNum, maxNum})
        self.proLb=G_addLb(upBackSprie, ccp(bgWidth*0.5,100), proStr, G_getLS(18,16), {anchorCcp=ccp(0.5,0)})
    
    if nextCfg==nil then
        self.bkgSp2:setVisible(false)
        if self.proLb then
            self.proLb:setString("")
        end
    end

    G_addWrapLb(upBackSprie, ccp(10, 35), getlocal("achievement_lb5"), G_getLS(20,16), bgWidth-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=ccc3(227,139,105)})

    return bgHeight
end

function playerAchievementHZDialog:initTableView()
    self.panelLineBg:setVisible(false)

    local upBackSprie=G_addScale9Sp(self.bgLayer, ccp(15, G_SH-82), "avt_infoBg.png", CCRect(79, 43, 1, 1), CCSizeMake(G_SW-30, 320), {anchorCcp=ccp(0,1), opacity=0} )
    local bgWidth,bgHeight=G_getW(upBackSprie),G_getH(upBackSprie)

    
    G_addSp_noPlist(self.bgLayer, "public/avt_bkg1.jpg", ccp(G_SW*0.5, G_SH-82), {anchorCcp=ccp(0.5,1)})

    -- tv2
    self.tvW2=bgWidth
    self.tvH2=bgHeight
    self.tvLen2=1
    local function callFun11(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun22(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(upBackSprie, ccp(0,0), self.layerNum, CCSizeMake(bgWidth, bgHeight), callFun11, callFun22, bgHeight, 1)

    -- local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img1.png", CCRect(168, 50, 10, 10),function () end)
    -- bkg:setContentSize(CCSizeMake(G_SW-20, G_SH-bgHeight-90-110))
    -- bkg:setAnchorPoint(ccp(0,0))
    -- bkg:setPosition(10,80)
    -- self.bgLayer:addChild(bkg)
    G_addSp_noPlist(self.bgLayer, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5,0)})

    local titleLb=GetTTFLabel(getlocal("achievement_lb10"),G_getLS(20,18))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(G_SW*0.5,G_SH-bgHeight-90-65)
    self.bgLayer:addChild(titleLb,2)

    -- tv
    self.tvW=G_SW
    self.tvH=160
    local function getLenFun()
        self.tvLen=math.ceil(SizeOfTable(achievementVoApi:getCJTb())/3)
        return self.tvLen
    end
    getLenFun()
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,80), self.layerNum, CCSizeMake(self.tvW, G_SH-bgHeight-90-160), callFun, callFun2, self.tvH, self.tvLen)

    local function gotoFun()
        G_closeAllCommonDialog()
        local td = playerVoApi:showPlayerDialog(4,self.layerNum,true)
        -- td:tabClick(3)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 20), getlocal("achievement_lb7"), "ac_common_btn1.png", "ac_common_btn2.png", gotoFun, {anchorCcp=ccp(0.5,0)})
end

function playerAchievementHZDialog:showSuccess()
    local function closeFun()
        self.maskSp:removeFromParentAndCleanup(true)
        self.maskSp=nil
    end
    self.maskSp=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=10, callFun=closeFun, layerNum=self.layerNum, opacity=200} )

    local sx=G_SW*0.5
    local sy=G_SH-300
    local pic=achievementVoApi:getCJIcon()
    local iconSp=G_addSp(self.maskSp, ccp(sx, sy), pic, {scale=1.2, anchorCcp=ccp(0.5, 0.5)})
    achievementVoApi:addEffSp(iconSp)
    sy=sy-G_getH(iconSp)
    G_addLb(self.maskSp, ccp(sx, sy), getlocal("achievement_lb2"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local function getStr(k, v)
        local key=getlocal("superEquip_attUp_"..k)
        if k=="dmg" or k=="accuracy" or k=="crit" then
            return getlocal("achievement_lb3",{key, v*100}).."%"
        else
            return getlocal("achievement_lb3",{key, v})
        end
    end

    sy=sy-5
    local tb,curCfg=achievementVoApi:getCJTb()
    for k,v in pairs(curCfg.attr) do
        sy=sy-25
        G_addLb(self.maskSp, ccp(sx, sy), getStr(k,v), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
    end

    sy=sy-80
    G_addWrapLb(self.maskSp, ccp(25, sy), getlocal("achievement_lb5"), G_getLS(20,16), G_SW-50, {anchorCcp=ccp(0,0.5), lbType="center"})

    G_addWrapLb(self.maskSp, ccp(25, 50), getlocal("achievement_lb9"), G_getLS(20,16), G_SW-50, {anchorCcp=ccp(0,0.5), lbType="center"})
end

function playerAchievementHZDialog:tvHandler(cell,idx,cellH)
    local cfg=achievementVoApi:getCJTb()

    local cfg1=cfg[idx*4+1]
    local cfg2=cfg[idx*4+2]
    local cfg3=cfg[idx*4+3]
    local cfg4=cfg[idx*4+4]
    local cfgTb={{cfg1,0.15}, {cfg2,0.39}, {cfg3,0.63}, {cfg4,0.85}}

    for i=1,4 do
        local cfg=cfgTb[i][1]
        local mx=cfgTb[i][2]
        if cfg then
            local bkg=G_addSp(cell, ccp(self.tvW*mx, self.tvH*0.5), "platWar_troopBg.png", {anchorCcp=ccp(0.5,0.5), scale=1.2} )
            local bkgW=G_getW(bkg)
            local bkgH=G_getH(bkg)
            local sp=G_addSp(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), achievementVoApi:getCJIcon(cfg.mid), {anchorCcp=ccp(0.5,0.5)})
            sp:setScale(bkgW/G_getW(sp))
            achievementVoApi:addEffSp(sp, cfg.mid)
            
        end
    end

end

function playerAchievementHZDialog:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    if self.tv2 then
        self.tv2:reloadData()
    end
end

function playerAchievementHZDialog:dispose()
    if self.avtLayer and self.avtLayer.dispose then
        self.avtLayer:dispose()
        self.avtLayer=nil
    end
end