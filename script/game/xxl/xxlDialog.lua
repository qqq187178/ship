xxlDialog=commonDialog:new()

function xxlDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    require "luascript/script/game/xxl/sxrpgCfg"
    require "luascript/script/game/xxl/xxlCJDialog"

    require "luascript/script/game/xxl/xxlUi/xxlBuyPrpoDialog"
    require "luascript/script/game/xxl/xxlUi/xxlBuyPrpoVo"
    require "luascript/script/game/xxl/xxlUi/xxlBuyPrpoVoApi"
    require "luascript/script/game/xxl/xxlUi/xxlRankDialog"
    require "luascript/script/game/xxl/xxlUi/xxlSelectSoliderDialog"
    require "luascript/script/game/xxl/xxlUi/xxlSelectSoliderVo"
    require "luascript/script/game/xxl/xxlUi/xxlSelectSoliderVoApi"
    require "luascript/script/game/xxl/xxlUi/xxlShipSp"
    require "luascript/script/game/xxl/xxlUi/xxlShipVo"
    require "luascript/script/game/xxl/xxlUi/xxlShipVoApi"

    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlUnlockSuccessDialog"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlShowAllSoliderDialog"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlShowAllSoliderVo"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlShowAllSoliderVoApi"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlShowSoliderDialog"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlShowSoliderVo"
    require "luascript/script/game/xxl/xxlUi/xxlShowAllSolider/xxlSoliderTip"

    require "luascript/script/game/xxl/xxlFight/xxlFightSceneDialog"
    require "luascript/script/game/xxl/xxlFight/xxlFightSceneVo"

    require "luascript/script/game/xxl/xxlUtils/xxlUiMag"
    require "luascript/script/game/xxl/xxlUtils/xxlEffMag"
    require "luascript/script/game/xxl/xxlUtils/xxlExportMag"
    self.fightScene=nil
    self.layerNum=layerNum
    return nc
end

function xxlDialog:showDialog(layerNum)
    require "luascript/script/game/xxl/xxlMag"
    local function callFun()
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlPublic.plist")


        spriteController:addPlist("public/miniGame/miniGameImage.plist")
        spriteController:addTexture("public/miniGame/miniGameImage.pvr.ccz")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local openDialog=xxlDialog:new()
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
        sceneGame:addChild(vd,layerNum)
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.sxrpg then
            xxlMag:ins():updateData(sData.data.sxrpg)

            callFun()
        end
    end
    socketHelper:sxrpg_init(realSwitchSubTab)

    base:addNeedRefresh(self)
end

function xxlDialog:tick()
    if G_isToday(base.serverTime)==false then
        print("........refresh......xxl.....0")
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sxrpg then
                xxlMag:ins():updateData(sData.data.sxrpg)

                self.tv:reloadData()
            end
        end
        socketHelper:sxrpg_init(realSwitchSubTab)
    end
    if base.sxrpg==0 then
        local vo=dailyActivityVoApi:getActivityVo("xxl")
        vo.stateChanged=true
    end
end

function xxlDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function eventDataFun( ... )   
        self:update()
    end
    self.xxFun=eventDataFun
    eventDispatcher:addEventListener("xxlDialogUpdate",self.xxFun)

    self.tvW=G_SW
    self.tvH=G_SH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = XXL_getTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)

    -- todo xxl1
    -- G_setCache("xxl_chapter_data", "")
    self:checkGo()
end

function xxlDialog:tvHandler(cell,idx,cellH)
    XXL_getLb(cell, ccp(G_SW*0.5,G_SH-40), getlocal("xxl_name"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5)})
    -- top
    G_addSp_noPlist(cell, "public/xxl/xxlBkg2.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1)})
    local zlpSy=G_SH-180

    G_addInfoBtn(cell, self.layerNum, ccp(G_SW-60, G_SH-120), 10, "xxl_fight_info",{touchNum=5, scale=1})

    local function showTargetHandler()
        local td=xxlCJDialog:new()
        td:init(self.layerNum+1)
    end
    XXL_getBtn(cell, self.layerNum, ccp(60,zlpSy), "", "miniGame_rewardIcon.png", "miniGame_rewardIcon.png", showTargetHandler, {anchorCcp=ccp(0.5,0)})

    local rewardLb=XXL_getWrapLb(cell, ccp(60,zlpSy), getlocal("xxl_fight_lb29"), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local function setShipHandler(a,b,ixs)
        xxlSelectSoliderDialog:showDialog(self.layerNum+1, ixs)
    end
    local shipY=G_SH-360
    local shipTb=xxlMag:ins():getShipTb()
    for i=1,5 do
        local bkgSp=XXL_getSp(cell, ccp(20+(i-1)*120, shipY), "xxl_p_itemBkg1.png", {anchorCcp=ccp(0,0), scale=0.9, callFun=setShipHandler, tag=i, layerNum=self.layerNum, touchNum=2})
        local shipId=shipTb[i]
        if shipId and shipId>0 then
            local shipVo=xxlShipVo:new(shipId)
            local shipSp=xxlShipSp:new(shipVo, bkgSp, self.layerNum)
        end
    end

    local btnY=G_SH-450
    local function lookShipHandler()
        xxlShowAllSoliderDialog:showDialog(self.layerNum+1)
    end
    XXL_getBtn(cell, self.layerNum, ccp(G_SW*0.3, btnY), getlocal("xxl_fight_lb3"), "ac_common_btn3.png", "ac_common_btn4.png", lookShipHandler, {anchorCcp=ccp(0.5,0.5), childNum=2})

    XXL_getBtn(cell, self.layerNum, ccp(G_SW*0.7, btnY), getlocal("xxl_fight_lb4"), "ac_common_btn3.png", "ac_common_btn4.png", setShipHandler, {anchorCcp=ccp(0.5,0.5), childNum=2})

    -- mid
    local midBkg=XXL_getScale9Sp(cell, ccp(20, G_SH-500), "xxl_p_img6.png", CCRect(168,50,1,1), CCSizeMake(G_SW-40, 280), {anchorCcp=ccp(0,1)})
    local midBkgW=XXL_getW(midBkg)
    XXL_getLb(midBkg, ccp(midBkgW*0.5, XXL_getH(midBkg)-15), getlocal("xxl_fight_lb2"), 22, {anchorCcp=ccp(0.5,0.5)})

    local posX={midBkgW*0.2, midBkgW*0.5, midBkgW*0.8}
    local posY=XXL_getCy(midBkg)
    local itemTb=xxlMag:ins():getItemTb()
    for i=1,3 do
        local function buyItemHandler(sIdx)
            local sd=xxlBuyPrpoDialog:new()
            local td=sd:init(self.layerNum+1, CCSizeMake(500, 600))
        end
        local bkg=XXL_getBtn(midBkg, self.layerNum, ccp(posX[i], posY), "", "xxl_p_useItemBkg.png", "xxl_p_useItemBkg.png", buyItemHandler, {anchorCcp=ccp(0.5,0.5), childNum=2, tag=i})
        if itemTb[i]>0 then
            XXL_getSp(bkg, XXL_getCenterP(bkg), "xxl_p_useItem"..i..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            XXL_getLb(bkg, ccp(XXL_getW(bkg)*0.5, -10), getlocal("xxl_fight_item_name"..i).."x"..itemTb[i], 22, {anchorCcp=ccp(0.5,0.5)})
        else
            XXL_getSp(bkg, XXL_getCenterP(bkg), "xxl_p_useItemPlus.png", {anchorCcp=ccp(0.5,0.5)})
        end
    end
    local curMaxchapter=math.min(xxlMag:ins().hlayer, sxrpgCfg.maxChapter)
    XXL_getLb(midBkg, ccp(XXL_getCx(midBkg), -10), getlocal("xxl_fight_lb7",{curMaxchapter}), 22, {anchorCcp=ccp(0.5,1)})

    -- bottom
    local bottomBkg=G_addSp_noPlist(cell, "public/allianceDomain/aD_contentBg.jpg", ccp(0,0), {anchorCcp=ccp(0,0)})

    XXL_getSp(bottomBkg, ccp(90,152), "xxl_p_zlpBkg.png", {anchorCcp=ccp(0,0.5), scaleX=1.5})
    local icon=XXL_getSp(bottomBkg, ccp(20,160), "xxl_p_zlp.png", {anchorCcp=ccp(0,0.5)})
    self.zlpLb=XXL_getLb(bottomBkg, ccp(120,152), getlocal("xxl_fight_lb1",{xxlMag:ins().rnum, sxrpgCfg.getLimit}), 22, {anchorCcp=ccp(0,0.5)})
    G_showPropDetail2("p5828",icon,nil,nil,self.layerNum,88,-326)

    local function rankHandler( ... )
        xxlRankDialog:showDialog(self.layerNum+1)
    end
    XXL_getBtn(bottomBkg, self.layerNum, ccp(G_SW-50, 120), "", "ac_common_rank.png", "ac_common_rank.png", rankHandler, {anchorCcp=ccp(1,0), childNum=2})

    local btimes=xxlMag:ins().btimes
    local freeMaxNum=sxrpgCfg.challengeLimit
    local needCost=sxrpgCfg.challengeCost[btimes+1]

    local function fightHandler()
        -- -----test------
        -- local chapterId=1
        -- local itemTb={10,10,10}--携带道具
        -- xxlMag:ins():setItemTb(itemTb)
        -- local shipTb=xxlMag:ins():getShipTb()
        -- local vo=xxlFightSceneVo:new(1, shipTb, itemTb)
        -- xxlFightSceneDialog:showDialog(self.layerNum, vo)
        -- do return end
        -- -----test------

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sxrpg then
                xxlMag:ins():updateData(sData.data.sxrpg)
                xxlMag:ins().fightOver=false--是否显示着战斗结果界面

                local chapterId=tonumber(sData.data.sxrpg.tlayer)+1
                local itemTb=sData.data.sxrpg.props--携带道具
                local shipTb=xxlMag:ins():getShipTb()

                local diffGems = playerVoApi:getGems()-(needCost or 0)
                playerVoApi:setValue("gems",diffGems)

                local vo=xxlFightSceneVo:new(1, shipTb, itemTb)
                xxlFightSceneDialog:showDialog(self.layerNum, vo)
            end
        end

        if shipTb[1]==nil and shipTb[2]==nil and shipTb[3]==nil and shipTb[4]==nil and shipTb[5]==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb11"),30)
            return
        elseif btimes>=freeMaxNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xxl_fight_lb12"),30)
            return
        end

        local function fightFun()
            socketHelper:sxrpg_buytimes(needCost, nil, realSwitchSubTab)
        end
        if needCost and needCost>0 then
            G_checkGem(needCost, getlocal("ac_jhxg_lb4",{needCost}),self.layerNum,fightFun)
        else
            socketHelper:sxrpg_buytimes(0, nil, realSwitchSubTab)
        end
    end
    XXL_getBtn(cell, self.layerNum, ccp(G_SW*0.5, 20), getlocal("xxl_fight_lb5"), "ac_common_btn1.png", "ac_common_btn2.png", fightHandler, {anchorCcp=ccp(0.5,0), childNum=2})
    local numLb=XXL_getLb(cell, ccp(G_SW*0.5, 100), getlocal("xxl_fight_lb6",{freeMaxNum-btimes, freeMaxNum}), 22, {anchorCcp=ccp(0.5,0.5)})
    
    return cell
end

function xxlDialog:checkGo()
    local str=G_getCache("xxl_chapter_data")
    if str==nil or str=="" then
        return false
    end
    local tb=G_Json.decode(str)

    if tb==nil then
        return false
    end

    if tb.itemTb and #tb.itemTb>0 then
        xxlMag:ins():setItemTb(tb.itemTb)
    end
    local clv=tonumber(G_Json.decode(tb.chapterLv)) or 1

    local str=G_getCache("xxl_chapter_data")
    if str and str~="" then
        local tb=G_Json.decode(str)
        if tb then
            local curChapter=tonumber(G_Json.decode(tb.chapterLv)) or 1
            local function fightFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sxrpg then
                    sData.data.sxrpg.tlayer=curChapter-1
                    xxlMag:ins():updateData(sData.data.sxrpg)
                    xxlMag:ins().fightOver=false--是否显示着战斗结果界面

                    local itemTb=sData.data.sxrpg.props--携带道具
                    local shipTb=xxlMag:ins():getShipTb()

                    local vo=xxlFightSceneVo:new(curChapter, shipTb, itemTb)
                    xxlFightSceneDialog:showDialog(self.layerNum, vo)
                end
            end
            local function sureFun()
                socketHelper:sxrpg_buytimes(0, nil, fightFun)
            end
            local function newFun()
                G_setCache("xxl_chapter_data","")
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.sxrpg then
                        G_setCache("xxl_chapter_data","")
                        xxlMag:ins():updateData(sData.data.sxrpg)
                        
                        local data={}
                        data.isWin=false
                        data.reward=sData.data.reward or {}
                        local isHasRd=false
                        for k,v in pairs(data.reward) do
                            isHasRd=true
                        end
                        if isHasRd==true then
                            FormatItem2(data.reward, true, true)
                        end
                        -- require "luascript/script/game/xxl/xxlFight/xxlFightSceneVoApi"
                        -- xxlFightSceneVoApi:showResultDialog(4, sceneGame, data)
                    else
                        G_closeAllCommonDialog()
                        xxlDialog:showDialog(4)
                    end
                end
                local key=self:getPw(curChapter)
                socketHelper:sxrpg_endgame(curChapter, false, key, 1, realSwitchSubTab)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),newFun,getlocal("dialog_title_prompt"),getlocal("xxl_fight_save_tips"),nil,self.layerNum+1,nil,nil,sureFun,getlocal("xxl_fight_save_btn2"),getlocal("confirm"))
        end
    end
end

function xxlDialog:getPw(curChapter)
    local cfg=sxrpgCfg.checkpointList[curChapter]
    local key=cfg.random
    local zTime=G_getWeeTs(base.serverTime)
    local pw=math.ceil(zTime/key)
    print(".........ds.........")
    print(curChapter, key, zTime, pw)
    return pw
end

function xxlDialog:update()
    self.tv:reloadData()
end

function xxlDialog:dispose()
    spriteController:removePlist("public/miniGame/miniGameImage.plist")
    spriteController:removeTexture("public/miniGame/miniGameImage.pvr.ccz")

    eventDispatcher:removeEventListener("xxlDialogUpdate",self.xxFun)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




