
resourceWarDialog=commonDialog:new()

function resourceWarDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tickCount=0
    self.layerNum=layerNum
    self.chatBg=nil
    return nc
end

function resourceWarDialog:showDialog(layerNum)
    require "luascript/script/config/gameconfig/resourceFightCfg"
    require "luascript/script/game/gamemodel/resourcesWar/resourcesWarVo"
    require "luascript/script/game/gamemodel/resourcesWar/resourcesWarCellVo"
    require "luascript/script/game/gamemodel/resourcesWar/resourcesWarCellVoApi"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarMap"
    require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarCell"

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.resourceFight then
            resourcesWarVoApi:updateData(sData.data.resourceFight)

            resourcesWarVoApi:setCrossIp(sData.data.kfurl)

            local function callBack(data)
                G_closeAllCommonDialog()
                local openDialog=resourceWarDialog:new(layerNum)
                local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
                sceneGame:addChild(vd,layerNum)
            end
            local group=resourcesWarVoApi:getVo().curMapIdx or 1
            resourcesWarVoApi:resourceFight_getMapList(group, callBack)
        end
    end
    socketHelper:resourceWar_refresh(realSwitchSubTab)
end

function resourceWarDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    spriteController:addPlist("public/resourcesWar/resourceWarCell.plist")
    spriteController:addTexture("public/resourcesWar/resourceWarCell.png")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addLb(self.bgLayer, ccp(G_SW*0.5,G_SH-35), getlocal("resourceWar_title"),22, {anchorCcp=ccp(0.5,0.5)})

    self.scene=G_getLayer()
    self.fightLayer=G_getLayer()
    self.bkgLayer=G_getLayer()
    self.effLayer=G_getLayer()
    self.UiLayer=G_getLayer()

    -- self.bgLayer:setOpacity(0)
    self.bgLayer:addChild(self.scene)

    self.troopsTb={}
    self:initScene()

    local isFirst=G_getCache("resourceWar_isFirst")
    if isFirst=="1" then
    else
        G_setCache("resourceWar_isFirst", "1")
        require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarDescDialog"
        local sd=resourceWarDescDialog:new()
        sd:init(self.layerNum)
    end
    return self.scene
end

function resourceWarDialog:dispose()
    spriteController:removePlist("public/resourcesWar/resourceWarCell.plist")
    spriteController:removeTexture("public/resourcesWar/resourceWarCell.png")

    if(eventDispatcher:hasEventHandler("resourceWar.refresh_mainUI",self.refresh_mainUI2)==true)then
        eventDispatcher:removeEventListener("resourceWar.refresh_mainUI",self.refresh_mainUI2)
    end

    eventDispatcher:removeEventListener("dimensionalWarMap.chat",self.dialogListener)

    self.chatBg=nil
    self.scene=nil
    self.fightLayer=nil
    self.bkgLayer=nil
    self.effLayer=nil
    self.UiLayer=nil

    self.bgLayer:removeAllChildrenWithCleanup(true)
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil

end

function resourceWarDialog:initScene()
    self.scene:addChild(self.bkgLayer, 1)
    self.scene:addChild(self.fightLayer, 2)
    self.scene:addChild(self.effLayer, 3)
    self.scene:addChild(self.UiLayer,  4)

    self.cellW=160
    self.cellH=160
    self.mapCellHNum=15
    self.mapCellLNum=15
    self.mapW=(self.mapCellLNum+1)*self.cellW
    self.mapH=(self.mapCellHNum+2.5)*self.cellH

    self:initMap()
    self:initUi()

    local function refresh_mainUI2()
        self:refresh_mainUI()
    end
    self.refresh_mainUI2=refresh_mainUI2
    eventDispatcher:addEventListener("resourceWar.refresh_mainUI",self.refresh_mainUI2)
end

function resourceWarDialog:refresh_mainUI()
    self:refresh_troops()
    self:refresh_fightNum()
    -- self:refresh_drawBtn()
end

-- function resourceWarDialog:refresh_drawBtn()
--     local canDraw=resourcesWarVoApi:getCanDrawReward()
--     self.drawBtn:setVisible(canDraw)
--     self.drawBtn:setPosition(canDraw and ccp(G_getPx(self.drawLb), G_getPy(self.drawLb)) or ccp(9999,0))
--     self.drawLb:setString(canDraw and getlocal("resourceWar_lb33") or "")
-- end

function resourceWarDialog:refresh_troops()
    local tInfoTb=resourcesWarVoApi:getVo().tInfoTb
    for i=1,3 do
        if self.troopsTb[i] then
            local ixs= tInfoTb[i][1] and i or i..i
            local str=tInfoTb[i][1] and getlocal("resourceWar_lb5",{tInfoTb[i][1]}) or getlocal("resourceWar_lb16")
            self.troopsTb[i][1]:initWithSpriteFrameName("resourceWar_shipIcon"..ixs..".png")
            self.troopsTb[i][2]:setString(str)
            self.troopsTb[i][1]:setPosition(ccp(G_getPx(self.troopsTb[i][1]), 50))
        end
        local canDraw=resourcesWarVoApi:getTroopsDrawTb(i)
        if canDraw==true then
            self.troopsTb[i][1]:setPosition(ccp(G_getPx(self.troopsTb[i][1]), 30))
            self.troopsTb[i][1]:initWithSpriteFrameName("resourceWar_box.png")
            self.troopsTb[i][2]:setString("")
        end
    end
end

function resourceWarDialog:refresh_fightNum()
    if self.buyBtn and self.buyLb then
        local maxNum=resourceFightCfg.dailyAttNums
        local vo=resourcesWarVoApi:getVo()
        local isShow=vo.times<maxNum
        self.buyBtn:setVisible(isShow)
        self.buyBtn:setPosition(isShow and ccp(G_SW-10, G_getPy(self.buyBtn)) or ccp(9999, G_getPy(self.buyBtn)))
        self.buyLb:setString(getlocal("resourceWar_lb10",{vo.times,maxNum}))
    end
end

function resourceWarDialog:initMap()
    local mapLayer=G_getLayer()
    G_setP(mapLayer, ccp(0, 0))
    G_setA(mapLayer, ccp(0, 0))
    self.fightLayer:addChild(mapLayer,1)

    local vo=resourcesWarVoApi:getVo()
    local chapterId=vo.curMapIdx or 1
    vo.curMapIdx=chapterId
    self.mapDataCfg={cellW=self.cellW, cellH=self.cellH, mapCellHNum=self.mapCellHNum, mapCellLNum=self.mapCellLNum, mapW=self.mapW, mapH=self.mapH}
    resourcesWarVoApi:initMap(mapLayer, self.layerNum, self.mapDataCfg, self)
    self.mapLayer=mapLayer
end

function resourceWarDialog:resetMap(chapterId)
    local vo=resourcesWarVoApi:getVo()
    if chapterId==vo.curMapIdx then
       do return end
    end
    vo.curMapIdx=chapterId
    if self.listView then
        local str=getlocal("resourceWar_lb5", {chapterId})
        self.listView:setDefLb(str)
    end
    local function closeFun()
    end
    local function removeFun()
        if self.maskSp then
            self.maskSp:removeFromParentAndCleanup(true)
            self.maskSp=nil
        end
    end
    self.maskSp=G_addScale9Sp(sceneGame, ccp(0,0), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, callFun=closeFun, layerNum=self.layerNum+5, opacity=200} )
    E_fadeOut(self.maskSp, 1.2, removeFun)
    G_addSp(self.maskSp, ccp(G_SW*0.5,G_SH*0.5), "resourceWar_img3.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.maskSp, ccp(G_SW*0.5,G_SH*0.5), getlocal("resourceWar_lb5",{chapterId}), G_getLS(30,25), {anchorCcp=ccp(0.5,0.5)})
    
    self.mapDataCfg={cellW=self.cellW, cellH=self.cellH, mapCellHNum=self.mapCellHNum, mapCellLNum=self.mapCellLNum, mapW=self.mapW, mapH=self.mapH}
    resourcesWarVoApi:resetMap(self.mapDataCfg)
end

function resourceWarDialog:initUi()
    local vo=resourcesWarVoApi:getVo()
    -- top
    local uiBkg=G_addScale9Sp(self.UiLayer, ccp(0, G_SH-80), "BlackBg.png", CCRect(1, 1, 2, 2), CCSizeMake(G_SW, 80), {anchorCcp=ccp(0,1), callFun=function()end, layerNum=self.layerNum, touchNum=6, opacity=200} )
    local timeStr1,timeStr2=resourcesWarVoApi:getCurTimeStr()
    G_addWrapLb(uiBkg, ccp(20,60), timeStr1, G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), lbType="left"})
    self.timeLb=G_addLb(uiBkg, ccp(20,20), timeStr2, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    -- selectMapBtn
    require "luascript/script/game/scene/gamedialog/CCListView"
    local idTb=resourcesWarVoApi:getMapRandomTb()
    local dataTb={}
    for k,v in pairs(idTb) do
        table.insert(dataTb, getlocal("resourceWar_lb5", {v}))
    end
    -- local len=#idTb
    -- for i=1,len do
    --     table.insert(dataTb, getlocal("resourceWar_lb5", {i}))
    -- end
    local listView=CCListView:new()
    local function callFun1(selectIdx)
        local mapIdx=idTb[selectIdx]
        local function callBack(data)
            self:resetMap(mapIdx)
        end
        resourcesWarVoApi:resourceFight_getMapList(mapIdx, callBack)
    end
    local picName={"resourceWar_layerBtn1.png", "resourceWar_layerImg.png", "resourceWar_layerImg.png", "resourceWar_layerBtn2.png"}
    local lvSp=listView:create(nil,dataTb,callFun1,self.layerNum, vo.curMapIdx ,idTb, 170, nil, nil, 1, {picName=picName, rowHeight=45})
    G_setA(lvSp, ccp(0.5,0))
    lvSp:setPosition(460, 20)
    uiBkg:addChild(lvSp)
    self.listView=listView
    -- local listBkg = tolua.cast(lvSp:getChildByTag(10),"CCSprite")
    -- lvSp:setPosition(listX,descY - listBkg:getContentSize().height*0.5)


    -- bottom
    local fightBkg=G_addScale9Sp(uiBkg, ccp(0, 0), "resourceWar_troopsBkg.png", CCRect(40, 40, 1, 1), CCSizeMake(280, 100), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=3, callFun=function()end} )
    G_addLb(fightBkg, ccp(G_getW(fightBkg)*0.5, G_getH(fightBkg)-5), getlocal("resourceWar_lb6"), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
    local function fightFun(a,b,tag)
        local canDraw=resourcesWarVoApi:getTroopsDrawTb(tag)
        if canDraw==true then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.resourceFight then
                    resourcesWarVoApi:updateData(sData.data.resourceFight)

                    local rd=sData.data.resourceFight.reward
                    if rd then
                        FormatItem2(rd,true,true)
                    end
                    self:refresh_mainUI()
                end
            end
            local info=resourcesWarVoApi:getVo().tInfoTb[tag]
            socketHelper:resourceWar_reward(2, info[1], info[2], nil, realSwitchSubTab)
        else
            local tInfoTb=resourcesWarVoApi:getVo().tInfoTb
            if tInfoTb[tag][1] then
                require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarTroopsInfoDialog"
                local tankInfo = resourceWarTroopsInfoDialog:new()

                tankInfo:init(tInfoTb[tag],self.layerNum, tag)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb24"),30)
            end
        end
    end
    local posxTb={0.2,0.5,0.8}
    local tInfoTb=resourcesWarVoApi:getVo().tInfoTb
    for i=1,3 do
        local ixs= tInfoTb[i][1] and i or i..i
        local str=tInfoTb[i][1] and getlocal("resourceWar_lb5",{tInfoTb[i][1]}) or getlocal("resourceWar_lb16")
        local sp=G_addSp(fightBkg, ccp(G_getW(fightBkg)*posxTb[i], 50), "resourceWar_shipIcon"..ixs..".png", {layerNum=self.layerNum, touchNum=4, callFun=fightFun, anchorCcp=ccp(0.5,0.5), tag=i})
        local lb=G_addLb(fightBkg, ccp(G_getW(fightBkg)*posxTb[i], 5), str, G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
        self.troopsTb[i]={sp,lb}

        local canDraw=resourcesWarVoApi:getTroopsDrawTb(i)
        if canDraw==true then
            sp:setPosition(ccp(G_getPx(sp), 30))
            sp:initWithSpriteFrameName("resourceWar_box.png")
            lb:setString("")
        end
    end

    -- btn
    local btnY=100
    local btnW=80
    G_addSp(self.bgLayer, ccp(0, btnY-50), "resourceWar_bkg.png", {anchorCcp=ccp(0,0), scaleX=G_SW/100, layerNum=self.layerNum, touchNum=3})
    local btnX=50
    -- 记录
    local function logFun()
        resourcesWarVoApi:showLogDialog(self.layerNum+1)
    end
    G_addSp(self.bgLayer, ccp(btnX, btnY), "ac_common_img2.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=logFun})
    G_addWrapLb(self.bgLayer, ccp(btnX-btnW*0.5, btnY), getlocal("resourceWar_lb7"), G_getLS(20,16), btnW, {anchorCcp=ccp(0,1), lbType="center"})
    -- 活动介绍
    local function jieShaoFun()
        require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarDescDialog"
        local sd=resourceWarDescDialog:new()
        sd:init(self.layerNum)
    end
    btnX=btnX+90
    G_addSp(self.bgLayer, ccp(btnX, btnY), "ac_common_img1.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=jieShaoFun})
    G_addWrapLb(self.bgLayer, ccp(btnX-btnW*0.5, btnY), getlocal("resourceWar_lb8"), G_getLS(20,14), btnW, {anchorCcp=ccp(0,1), lbType="center"})
    -- 小助手
    local function helpFun()
        require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarHelpDialog"
        local sd=resourceWarHelpDialog:new()
        sd:init(self.layerNum)
    end
    btnX=btnX+90
    G_addSp(self.bgLayer, ccp(btnX, btnY), "resourceWar_ministerBtn.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=helpFun})
    G_addWrapLb(self.bgLayer, ccp(btnX-btnW*0.5, btnY), getlocal("resourceWar_lb9"), G_getLS(20,16), btnW, {anchorCcp=ccp(0,1), lbType="center"})

    -- 资源回收
    local function drawFun()
        local function callBack(dataTb)
            local data={}
            for k,v in pairs(dataTb) do
                local info=G_Json.decode(v)
                local getResNum=resourcesWarVoApi:getCurSyNum(tonumber(info[5]), tonumber(info[6]), tonumber(info[7]), tonumber(info[3]), tonumber(info[4]))
                if getResNum>0 then
                    info.getResNum=getResNum
                    table.insert(data, info)
                end
            end

            local function sortFun(a, b)
                if a[7] and b[7] and tonumber(a[7])>tonumber(b[7]) then
                    return true
                end
            end
            table.sort(data, sortFun)

            if data and SizeOfTable(data)>0 then
                require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarAwardcDialog"
                local sd=resourceWarAwardcDialog:new()
                sd:init(self.layerNum, data)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb40"),30)
            end
        end
        resourcesWarVoApi:resourceFight_getResourceBoxList(callBack)
    end
    btnX=btnX+100
    G_addSp(self.bgLayer, ccp(btnX, btnY), "resourceWar_box2.png", {anchorCcp=ccp(0.5,0), layerNum=self.layerNum, touchNum=3, callFun=drawFun})
    G_addWrapLb(self.bgLayer, ccp(btnX-btnW*0.5, btnY), getlocal("resourceWar_lb33"), G_getLS(20,14), btnW, {anchorCcp=ccp(0,1), lbType="center"})
    -- self:refresh_drawBtn()

    -- 攻占次数
    local maxNum=resourceFightCfg.dailyAttNums
    local function buyFun()
        local buyNum=math.min(vo.buytimes+1, #resourceFightCfg.cost)
        local goldNum=resourceFightCfg.cost[buyNum]
        local function goBuyFun()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.resourceFight then
                    resourcesWarVoApi:updateData(sData.data.resourceFight)

                    local vo=resourcesWarVoApi:getVo()
                    self:refresh_fightNum()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb23"),30)
                    playerVoApi:setGems(playerVoApi:getGems()-goldNum)
                end
            end
            socketHelper:resourceWar_buytimes(goldNum, realSwitchSubTab)
        end
        if resourcesWarVoApi:canAtt() then
            G_checkGem(goldNum,getlocal("resourceWar_lb11",{goldNum, 1}),self.layerNum,goBuyFun)
        end
    end
    self.buyLb=G_addLb(self.bgLayer, ccp(G_SW-80, btnY+5), getlocal("resourceWar_lb10",{vo.times,maxNum}), G_getLS(20,16), {anchorCcp=ccp(1,0.5)})
    self.buyBtn=G_addSp(self.bgLayer, ccp(G_SW-10, btnY+5), "ac_common_plus.png", {anchorCcp=ccp(1,0.5), layerNum=self.layerNum, touchNum=3, callFun=buyFun})
    self:refresh_fightNum()

    -- chat
    -- local function showChatDialog()
    --     chatVoApi:showChatDialog(self.layerNum+1)
    -- end
    -- local chatBkg=G_addScale9Sp(self.bgLayer, ccp(0, 0), "chat_bkg3.png", CCRect(45,45,1,1), CCSizeMake(G_SW,90), {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=3, callFun=showChatDialog} )
    -- G_addScale9Sp(chatBkg, ccp(10, G_getH(chatBkg)*0.5), "chat_bkg2.png", CCRect(20,20,1,1), CCSizeMake(G_SW-100,50), {anchorCcp=ccp(0,0.5)} )
    -- G_addSp(chatBkg, ccp(G_SW-20, G_getH(chatBkg)*0.5), "chat_btn5.png", {anchorCcp=ccp(1,0.5)})
    -- self.chatBg=chatBkg
    self:initChat()
end

function resourceWarDialog:initChat()
    local chatBg,chatMenu=G_initChat(self.bgLayer,self.layerNum,true,1,11,0,nil,0,3)
    chatBg:setTouchPriority(-(self.layerNum-1)*20-2)
    chatBg:setIsSallow(true)
    chatMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.chatBg=chatBg

    local function dialogListener(event,data)
        if self.chatBg then
            G_setLastChat(self.chatBg,false,1,11)
        end
    end
    self.dialogListener=dialogListener
    eventDispatcher:addEventListener("dimensionalWarMap.chat",self.dialogListener)
end

function resourceWarDialog:tick()
    self.tickCount=self.tickCount+1
    if self.timeLb then
        local timeStr1,timeStr2=resourcesWarVoApi:getCurTimeStr()
        self.timeLb:setString(timeStr2)
    end
    if self.tickCount>30 then
        self.tickCount=0
        resourcesWarVoApi:refreshMap()
    end

    if self.chatBg then
        G_setLastChat(self.chatBg,false,1,11)
    end
end



