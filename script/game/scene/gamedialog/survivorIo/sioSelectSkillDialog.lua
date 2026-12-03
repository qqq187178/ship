-- 角色升级选择技能界面
sioSelectSkillDialog=smallDialog:new()

function sioSelectSkillDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function sioSelectSkillDialog:dispose()
    base.allShowedCommonDialog=base.allShowedCommonDialog-1

    sioFightVoApi:checkShowSelectSkillDialog(1)
end

function sioSelectSkillDialog:init(layerNum)
    sioFightVoApi:getFgithVo():pause()
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    self.thisW=G_SW
    self.thisH=700

    local function nilFunc()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer:setPosition(G_SW*0.5, G_SH*0.5)
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer:setOpacity(0)

    G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0,0), childNum=1, layerNum = self.layerNum})

    self:show()

    local titleBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH), "zjdmx_fight_titleBkg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5+5), getlocal("sio_skill_select_title"), 25, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(158,100,42)})

    local playerVo=sioFightVoApi:getPlayerVo()

    local stb=sioSelectSkillVoApi:getSelectSkillList()
    local function clkFun(a,b,tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local playerVo=sioFightVoApi:getPlayerVo()
        playerVo:selectSkill(stb[tag])
        self:close()
    end

    local posTb = G_getIconSequencePosx(2,210,self.thisW*0.5,#stb)
    for i=1,#stb do
        local scfg=stb[i]
        local cardSp=G_addSp(self.bgLayer, ccp(posTb[i], self.thisH- G_getH(titleBkg)), "zjdmx_skill_select_cellBkg.png", {anchorCcp = ccp(0.5,1), callFun = clkFun, tag=i, layerNum=self.layerNum, touchNum=4})
        local cw=G_getW(cardSp)
        local ch=G_getH(cardSp)
        local titleLb=G_addWrapLb(cardSp, ccp(5, ch-21), getlocal("zjdmx_skill_name_s"..scfg.sType), G_getLS(20, 16), cw-10, {anchorCcp = ccp(0, 0.5), lbType = "center"})
        if string.sub(scfg.sid, -1)=="1" then
            G_addSp(cardSp, ccp(-5, ch+5), "zjdmx_skill_select_new.png", {anchorCcp = ccp(0,1)})
        end
        local skillIconStr="zjdmx_skill_icon_s"..scfg.sType..".png"
        
        local skillIcon=G_addSp(cardSp, ccp(cw*0.5, ch-120), skillIconStr, {anchorCcp = ccp(0.5, 0.5), scale=1.2})

        for i=1,scfg.limit do
            local starBkg=G_addSp(cardSp, ccp(10+(i-1)*36, 30), "zjdmx_skill_select_starBkg.png", {anchorCcp = ccp(0, 0.5), scale=0.8})
            if i<=scfg.level then
                G_addSp(starBkg, G_getC(starBkg), "zjdmx_skill_select_star.png", {anchorCcp = ccp(0.5, 0.5)})
            end
        end

        local descStr=getlocal("zjdmx_skill_desc_"..(scfg.sType>=100 and "s"..scfg.sType or scfg.sid), self:getDescParms(scfg))
        -- local descLb=G_addWrapLb(cardSp, ccp(5, 105), descStr, G_getLS(18, 16), cw-10, {anchorCcp = ccp(0, 0.5), lbType = "center"})
        G_addLabelView(cardSp, self.layerNum+1, ccp(8, 55), CCSizeMake(cw-12, 105), descStr, {fontsize=G_getLS(18,16), anchorCcp=ccp(0, 0), touchNum=3})
    
    end

    G_addWrapLb(self.bgLayer, ccp(20, self.thisH- G_getH(titleBkg)-400), getlocal("zjdmx_skill_select_desc"), G_getLS(22, 18), 600, {anchorCcp = ccp(0, 0.5), lbType = "center"})

    local sVoTb1, sVoTb2 = playerVo:getSkillTb()
    local skillIconBkgLeft=G_addSp(self.bgLayer, ccp(28, self.thisH- G_getH(titleBkg)-450), "zjdmx_skill_select_iconBkgLeft.png", {anchorCcp = ccp(0, 1)})
    for i=1,4 do
        local skillBkg=G_addSp(skillIconBkgLeft, ccp(55+(i-1)*55, G_getH(skillIconBkgLeft)*0.5), "zjdmx_skill_select_iconBkg.png", {anchorCcp = ccp(0, 0.5), scale=0.5})
        if sVoTb1[i] then
            local icon = G_addSp(skillBkg, G_getC(skillBkg), "zjdmx_skill_icon_s"..sVoTb1[i].sType..".png", {anchorCcp = ccp(0.5, 0.5)})
            icon:setScale(100/math.max(G_getW(icon), G_getH(icon)))
        end
    end

    local skillIconBkgRight=G_addSp(self.bgLayer, ccp(self.thisW-28, self.thisH- G_getH(titleBkg)-450), "zjdmx_skill_select_iconBkgRight.png", {anchorCcp = ccp(1, 1)})
    for i=1,4 do
        local skillBkg=G_addSp(skillIconBkgRight, ccp(85+(i-1)*55, G_getH(skillIconBkgRight)*0.5), "zjdmx_skill_select_iconBkg.png", {anchorCcp = ccp(1, 0.5), scale=0.5})
        if sVoTb2[i] then
            local icon = G_addSp(skillBkg, G_getC(skillBkg), "zjdmx_skill_icon_s"..sVoTb2[i].sType..".png", {anchorCcp = ccp(0.5, 0.5), scale=0.8})
            icon:setScale(100/math.max(G_getW(icon), G_getH(icon)))
        end
    end

    sceneGame:addChild(self.dialogLayer,layerNum)
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    return self.dialogLayer
end

function sioSelectSkillDialog:getDescParms(scfg)
    if scfg.sType>=100 then
        return {scfg.buffRate*100}
    end
end

