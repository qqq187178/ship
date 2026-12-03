heroMinisterSkillStoreDialog=smallDialog:new()

function heroMinisterSkillStoreDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function heroMinisterSkillStoreDialog:init(layerNum,heroMinisterVo,callBack)
    local strHeight2 = G_getLS(40,25)
    self.layerNum=layerNum

    self.isTouch=true
    self.isUseAmi=true
    self.callBack=callBack

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(600, 800)
    self.bgLayer:setContentSize(self.bgSize)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.heroMinisterVo=heroMinisterVo

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabelWrap(getlocal("heroMiniSter_lb54"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
    dialogBg:addChild(titleLb,2)

    local mh=(G_SH-self.bgSize.height)*0.5
    local function nilFunc()
    end
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    topBg:setTouchPriority(-(layerNum-1)*20-6)
    local rect=CCSizeMake(640,mh)
    topBg:setContentSize(rect)
    topBg:setOpacity(0)
    topBg:setAnchorPoint(ccp(0,0))
    topBg:setPosition(ccp(0,self.bgLayer:getContentSize().height))
    dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,mh)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,1))
    bottomBg:setPosition(ccp(0,0))
    dialogBg:addChild(bottomBg)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    self:show()

    self.curTabIdx=1
    self.tabTb={}
    -- btn
    local function clkTabFun(a,b,tag)
        print("clkTabFun", self.curTabIdx, tag)
        if tag==self.curTabIdx then
            do return end
        end
        self.tabTb[self.curTabIdx][1]:setOpacity(0)
        self.tabTb[self.curTabIdx][2]:setOpacity(255)
        self.curTabIdx=tag
        self.tabTb[self.curTabIdx][1]:setOpacity(255)
        self.tabTb[self.curTabIdx][2]:setOpacity(0)
        self:updateUI()
    end

    local sy=self.bgSize.height-80
    local btnW=140
    for i=1,3 do
        local opacity1=self.curTabIdx==i and 255 or 0
        local opacity2=self.curTabIdx==i and 0 or 255
        local btnX=90+(i-1)*btnW
        local btn1=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_tabBtn1.png", {layerNum=self.layerNum, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity1, tag=i})
        local btn2=G_addSp(self.bgLayer, ccp(btnX,sy), "minister_tabBtn2.png", {layerNum=self.layerNum, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity2, tag=i})
        local btnLb=G_addWrapLb(self.bgLayer, ccp(btnX+2, sy), getlocal("heroMiniSter_skill_tab_"..(i+1)), G_getLS(20,18), btnW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
        table.insert(self.tabTb, {btn1, btn2})
    end

    -- tv
    self.tvW=self.bgSize.width
    self.tvH=self:getH()
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum+1, CCSizeMake(self.tvW, sy-35), callFun, callFun2, self.tvH, 1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function heroMinisterSkillStoreDialog:getH()
    local skillTb=heroMinisterVoApi:getHasSkill(self.curTabIdx)
    local y=math.ceil(#skillTb/4)-1
    local cardH=160
    return y*cardH+120
end

function heroMinisterSkillStoreDialog:updateUI()
    if self and self.tv then
        self.tv:reloadData()
    end
end

function heroMinisterSkillStoreDialog:tvHandler(cell,idx,cellH)
    local skillTb=heroMinisterVoApi:getHasSkill(self.curTabIdx)
    self.heroMinisterVo=heroMinisterVoApi:getMinisterVoByMid(self.heroMinisterVo.mid)
        
    local function callBack()
        if self.callBack then
            self:callBack()
        end
        self:close()
    end
    local function clkCardFun(a,b,tag)
        print("show info", tag)
        heroMinisterVoApi:showSkillInfoDialog(self.layerNum+1, skillTb[tag].eid, callBack, self.heroMinisterVo.mid)
    end
    local cardW=150
    local cardH=150
    for k,v in pairs(skillTb) do
        local x=(k-1)%4
        local y=math.ceil(k/4)-1
        local skillInfo=heroMinisterVoApi:getBuffInfo(v.eid)
        local cfg=ministerCfg.buffEffectList[v.eid]

        local hasNum=heroMinisterVoApi:getBagNum(cfg.fid)
        local neednum=ministerCfg.sFragmentList[cfg.fid].needNums
        local fColor=G_ColorWhite
        if hasNum>=neednum then
            fColor=G_ColorEquipGreen
        end
        
        local tfIcon=cfg.icon
        if self.heroMinisterVo.skillId==v.eid then --当前
            G_addWrapLb(cell, ccp(x*cardW, self.tvH-y*cardH-36), getlocal("heroMiniSter_lb42"), G_getLS(18,16), cardW-6, {anchorCcp=ccp(0, 0), lbType="center"})
        elseif skillInfo.isHas==false then --合成
            local hasNum=skillInfo.hasNum_sp
            local maxNum=skillInfo.maxNum_hc
            local sp=G_addSp(cell, ccp(x*cardW+16, self.tvH-y*cardH-22), "minister_sp_small.png", { anchorCcp=ccp(0,0.5)})
            local numLb=G_addLb(cell, ccp(G_getPx(sp)+G_getW(sp), G_getPy(sp)), FormatNumber(hasNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5), fColor=fColor})
        elseif skillInfo.isUse==true then --拥有
            local mid=heroMinisterVoApi:getSkillTb()[v.eid][2]
            local ministerName=getlocal(ministerCfg.ministerList[mid].name)
            G_addWrapLb(cell, ccp(x*cardW, self.tvH-y*cardH-36), ministerName, G_getLS(18,16), cardW-6, {anchorCcp=ccp(0, 0), lbType="center"})
        end

        local iconbg="minister_skill_bkg"..cfg.attrType..".png"
        local lx=x*cardW+20
        local ly=self.tvH-y*cardH-36
        local iconBg=G_addSp(cell, ccp(lx, ly), iconbg, {anchorCcp=ccp(0,1)})
        local cardSp=G_addSp(cell, ccp(lx, ly), tfIcon, {layerNum=self.layerNum, touchNum=2, callFun=clkCardFun, anchorCcp=ccp(0,1), tag=k})

        if cfg.quality==2 then
            G_addSp(cell, ccp(lx+6, ly+6), "minister_skill_hg.png", {anchorCcp=ccp(0.5,1)})
        end

    end
end

function heroMinisterSkillStoreDialog:dispose()
end