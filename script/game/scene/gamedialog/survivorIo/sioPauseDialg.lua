sioPauseDialg=smallDialog:new()

function sioPauseDialg:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function sioPauseDialg:dispose()
    sioFightVoApi:getFgithVo():start()
end

function sioPauseDialg:init(layerNum)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    self.thisW=G_SW
    self.thisH=735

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

    local titleBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH), "zjdmx_fight_pause_titleBkg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5-3), getlocal("sio_pause_title"), 25, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(158,100,42)})

    local playerVo=sioFightVoApi:getPlayerVo()
    local sVoTb1, sVoTb2 = playerVo:getSkillTb()
    local skillBkg_top=G_addSp(self.bgLayer, ccp(23, self.thisH- G_getH(titleBkg)-25), "zjdmx_fight_pause_bkg.png", {anchorCcp = ccp(0, 1)})
    local tw,th=G_getW(skillBkg_top),G_getH(skillBkg_top)
    G_addSp(skillBkg_top, ccp(4, th), "zjdmx_fight_pause_titleBkg1.png", {anchorCcp = ccp(0, 1), childNum=1})
    G_addLb(skillBkg_top, ccp(G_getW(skillBkg_top)*0.5, G_getH(skillBkg_top)-18), getlocal("zjdmx_pause_title1"), 22, {anchorCcp=ccp(0.5, 0.5)})
    local posTb = {ccp(20,th-60), ccp(150, th-60), ccp(20,th-210), ccp(150, th-210)}
    for i=1,4 do
        local skillBkg=G_addSp(skillBkg_top, posTb[i], "zjdmx_fight_pause_iconBkg.png", {anchorCcp = ccp(0, 1)})

        local skillVo=sVoTb1[i]
        if skillVo then
            local iconBkg = G_addSp(skillBkg, ccp(G_getW(skillBkg)*0.5, G_getH(skillBkg)-10), "zjdmx_skill_select_iconBkg.png", {anchorCcp = ccp(0.5, 1)})
            local icon = G_addSp(iconBkg, G_getC(iconBkg), "zjdmx_skill_icon_s"..skillVo.sType..".png", {anchorCcp = ccp(0.5, 0.5)})
            icon:setScale(100/math.max(G_getW(icon), G_getH(icon)))

            for i=1,skillVo.cfg.limit do
                local starBkg=G_addSp(skillBkg, ccp(5+(i-1)*22, 20), "zjdmx_skill_select_starBkg.png", {anchorCcp = ccp(0, 0.5), scale=0.45})
                if i<=skillVo.cfg.level then
                    G_addSp(starBkg, G_getC(starBkg), "zjdmx_skill_select_star.png", {anchorCcp = ccp(0.5, 0.5)})
                end
            end
        end
    end

    local skillBkg_bottom=G_addSp(self.bgLayer, ccp(self.thisW-23, G_getPy(skillBkg_top)), "zjdmx_fight_pause_bkg.png", {anchorCcp = ccp(1, 1)})
    G_addSp(skillBkg_bottom, ccp(4, th), "zjdmx_fight_pause_titleBkg2.png", {anchorCcp = ccp(0, 1), childNum=1})
    G_addLb(skillBkg_bottom, ccp(G_getW(skillBkg_bottom)*0.5, G_getH(skillBkg_bottom)-18), getlocal("zjdmx_pause_title2"), 22, {anchorCcp=ccp(0.5, 0.5)})
    for i=1,4 do
        local skillBkg=G_addSp(skillBkg_bottom, posTb[i], "zjdmx_fight_pause_iconBkg.png", {anchorCcp = ccp(0, 1)})

        local skillVo=sVoTb2[i]
        if skillVo then
            local iconBkg = G_addSp(skillBkg, ccp(G_getW(skillBkg)*0.5, G_getH(skillBkg)-10), "zjdmx_skill_select_iconBkg.png", {anchorCcp = ccp(0.5, 1)})
            local icon = G_addSp(iconBkg, G_getC(iconBkg), "zjdmx_skill_icon_s"..skillVo.sType..".png", {anchorCcp = ccp(0.5, 0.5)})
            icon:setScale(100/math.max(G_getW(icon), G_getH(icon)))

            for i=1,skillVo.cfg.limit do
                local starBkg=G_addSp(skillBkg, ccp(5+(i-1)*22, 20), "zjdmx_skill_select_starBkg.png", {anchorCcp = ccp(0, 0.5), scale=0.45})
                if i<=skillVo.cfg.level then
                    G_addSp(starBkg, G_getC(starBkg), "zjdmx_skill_select_star.png", {anchorCcp = ccp(0.5, 0.5)})
                end
            end
        end
    end

    local function callFun()
        self:close()
    end
    local goOnBtn=G_addSp(self.bgLayer, ccp(self.thisW*0.75,60), "zjdmx_btn_blue.png", {anchorCcp = ccp(0.5,0), callFun = callFun, layerNum=self.layerNum, touchNum=4})
    G_addLb(goOnBtn, G_getC(goOnBtn), getlocal("ac_planegame_fight_over_btn2"), 25, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(37,57,64)})

    local function quitFun()
        zjdmxVoApi:showSureSD(self.layerNum+1, getlocal("zjdmx_fight_quit_tips"), function()
            self:close()
            sioFightVoApi:closeFightScene()
        end)
    end
    local goOnBtn=G_addSp(self.bgLayer, ccp(self.thisW*0.25, 60), "zjdmx_btn_yellow.png", {anchorCcp = ccp(0.5,0), callFun = quitFun, layerNum=self.layerNum, touchNum=4})
    G_addLb(goOnBtn, G_getC(goOnBtn), getlocal("exit"), 25, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(37,57,64)})

    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer
end

