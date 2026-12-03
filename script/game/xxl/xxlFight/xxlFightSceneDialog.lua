xxlFightSceneDialog=commonDialog:new()

function xxlFightSceneDialog:new(layerNum, vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    require "luascript/script/game/xxl/xxlFight/xxlFightSceneMag"
    require "luascript/script/game/xxl/xxlFight/xxlFightSceneVoApi"
    require "luascript/script/game/xxl/xxlFight/xxlFightSceneEff"
    require "luascript/script/game/xxl/xxlFight/xxlFightSceneResultDialog"

    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterMag"
    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterConst"
    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterEff"
    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterSp"
    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterVo"
    require "luascript/script/game/xxl/xxlFight/xxlMonster/xxlMonsterVoApi"

    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderMag"
    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderConst"
    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderEff"
    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderSp"
    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderVo"
    require "luascript/script/game/xxl/xxlFight/xxlSolider/xxlSoliderVoApi"

    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCellMag"
    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCellEff"
    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCell"
    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCellVo"
    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCellVoApi"
    require "luascript/script/game/xxl/xxlFight/xxlCell/xxlCellConst"

    self.layerNum=layerNum
    self.vo=vo
    return nc
end

function xxlFightSceneDialog:showDialog(layerNum, chapterId)
    G_closeAllCommonDialog()
    local openDialog=xxlFightSceneDialog:new(layerNum, chapterId)
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(G_SW,G_SH),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function xxlFightSceneDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlMap.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlFightScene.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff6.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff7.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.scene=XXL_getLayer()
    self.fightLayer=XXL_getLayer()
    self.bkgLayer=XXL_getLayer()
    self.effLayer=XXL_getLayer()
    self.UiLayer=XXL_getLayer()
    self.monsterMag=xxlMonsterMag:new()
    self.soliderMag=xxlSoliderMag:new()
    xxlCellEff:ins():setEffLayer(self.effLayer)
    xxlMonsterEff:ins():setEffLayer(self.effLayer)
    xxlSoliderEff:ins():setEffLayer(self.effLayer)
    xxlFightSceneMag:ins():setScene(self.scene)

    self.playBtn=nil
    self.pauseBtn=nil
    self.cBtn=nil
    self.titleLb=nil
    self.itemLbTb={}

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    XXL_setP(self.closeBtn, ccp(9999,0))
    self.bgLayer:addChild(self.scene)

    local clv,mtb,stb,ctb=self:checkFightData()

    self.curChapter=clv and tonumber(clv) or 1
    
    self:initScene()
    self:initMonster(mtb)
    self:initSolider(stb)
    self:initCell(ctb)
    self:initItem()
    -- 下一关
    local function nextChapterHandler()
        local function nextFun()
            -- 当前关卡配置
            local curChapter=xxlMag:ins():getCurChapter()+1

            self.titleLb:setString(getlocal("xxl_fight_title",{curChapter}))
            self.vo.chapterCfg=sxrpgCfg.checkpointList[curChapter]
            -- 当前敌人排布Id
            self.vo.monsterIdTb=self.vo.chapterCfg.npc
            -- 当前关卡颜色生成概率
            self.vo.colorRate=self.vo.chapterCfg.colorRate

            -- 重置地图
            xxlCellMag:ins():setGlTb(self.vo.colorRate)
            -- xxlCellMag:ins():resetMap(self.vo.colorRate)
            -- 重置怪物
            xxlMonsterMag:ins():resetMonster(self.mLayer, self.vo)

            xxlSoliderMag:ins():nextChapter()
            xxlCellMag:ins().touchState="waitBegan"

            xxlFightSceneVoApi:saveDataHandler()
        end

        nextFun()
    end
    self.nextChapterHandler=nextChapterHandler
    eventDispatcher:addEventListener("Event_xxl_fight_nextChapter",self.nextChapterHandler)


    local function attEventFun()
        xxlFightSceneVoApi:checkAllDie()
        
        if xxlCellMag:ins().touchState=="over" then
            xxlFightSceneMag:ins():fightOver()
        end
    end
    eventDispatcher:addEventListener("xxlAttEvet",attEventFun)

    return self.scene
end

function xxlFightSceneDialog:checkFightData()
    local str=G_getCache("xxl_chapter_data")
    if str==nil or str=="" then
        return 1
    end
    local tb=G_Json.decode(str)

    if tb==nil then
        return 1
    end

    if tb.itemTb and #tb.itemTb>0 then
        xxlMag:ins():setItemTb(tb.itemTb)
    end
    local clv=tonumber(G_Json.decode(tb.chapterLv)) or 1
    local mtb=G_Json.decode(tb.monster)
    local stb=G_Json.decode(tb.soliderTb)
    local ctb=G_Json.decode(tb.cellTb)

    -- print("get.......adsf")
    -- G_dayin(tb)

    return clv,mtb,stb,ctb
end

function xxlFightSceneDialog:initScene()
    self.scene:addChild(self.bkgLayer, 1)
    self.scene:addChild(self.fightLayer, 2)
    self.scene:addChild(self.effLayer, 3)
    self.scene:addChild(self.UiLayer,  4)

    -- bkg
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg = LuaCCScale9Sprite:create("public/xxl/xxlBkg.jpg",CCRect(0, 0, 640, 960),CCRect(295, 950, 1, 1),function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setContentSize(CCSizeMake(G_SW,G_SH))
    XXL_setP(xxBkg, ccp(0,0))
    XXL_setA(xxBkg, ccp(0,0))
    self.bkgLayer:addChild(xxBkg,1)
    XXL_getScale9Sp(self.fightLayer, ccp(0, 0), "xxl_fs_bottomBkg.png", CCRect(253,108,1,1), CCSizeMake(G_SW, 216), {anchorCcp=ccp(0,0), childNum=2})

    -- eff

    -- ui
    local uiSy=G_SH-5
    XXL_getSp(self.UiLayer, ccp(10,uiSy), "xxl_fs_kz.png", {anchorCcp=ccp(0,1)})
    local titleBkg=XXL_getSp(self.UiLayer, ccp(G_SW*0.5,G_SH), "xxl_fs_topBkg.png", {anchorCcp=ccp(0.5,1)})
    self.titleLb=XXL_getLb(titleBkg, XXL_getCenterP(titleBkg), getlocal("xxl_fight_title",{self.curChapter}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.2)})

    local btnX=G_SW-160
    -- local function playHandler()
    --     XXL_setP(self.playBtn, ccp(9999,uiSy))
    --     XXL_setP(self.pauseBtn, ccp(btnX,uiSy))
    -- end
    -- self.playBtn=XXL_getBtn(self.UiLayer, self.layerNum, ccp(btnX,uiSy), "", "xxl_p_playBtn.png", "xxl_p_playBtn.png", playHandler, {anchorCcp=ccp(0,1), childNum=2})
    -- XXL_setP(self.playBtn, ccp(9999,uiSy))
    
    -- local function pauseHandler()
    --     XXL_setP(self.pauseBtn, ccp(9999,uiSy))
    --     XXL_setP(self.playBtn, ccp(btnX,uiSy))
    -- end
    -- self.pauseBtn=XXL_getBtn(self.UiLayer, self.layerNum, ccp(btnX,uiSy), "", "xxl_p_pauseBtn.png", "xxl_p_pauseBtn.png", pauseHandler, {anchorCcp=ccp(0,1), childNum=2})

    local function closeHandler()
        local function sureFun()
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
                    require "luascript/script/game/xxl/xxlFight/xxlFightSceneVoApi"
                    xxlFightSceneVoApi:showResultDialog(4, sceneGame, data)
                else
                    self:close()
                    G_closeAllCommonDialog()
                    xxlDialog:showDialog(4)
                end
            end
            local curChapter=xxlMag:ins():getCurChapter()+1
            local key=self:getPw(curChapter)
            socketHelper:sxrpg_endgame(curChapter, false, key, 1, realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),newFun,getlocal("dialog_title_prompt"),getlocal("xxl_fight_quit_tips"),nil,self.layerNum+1,nil,nil,sureFun,getlocal("xxl_fight_save_btn3"),getlocal("activity_shengdanbaozang_nextBtn"))
    end
    self.cBtn=XXL_getBtn(self.UiLayer, self.layerNum, ccp(btnX+80,uiSy), "", "xxl_p_closeBtn.png", "xxl_p_closeBtn.png", closeHandler, {anchorCcp=ccp(0,1)})

end

function xxlFightSceneDialog:getPw(curChapter)
    local cfg=sxrpgCfg.checkpointList[curChapter]
    local key=cfg.random
    local zTime=G_getWeeTs(base.serverTime)
    local pw=math.ceil(zTime/key)
    print(".........ds.........")
    print(curChapter, key, zTime, pw)
    return pw
end

function xxlFightSceneDialog:initMonster(mtb)
    local mLayer=XXL_getLayer()
    XXL_setP(mLayer, ccp(XM_sx, XM_sy))
    XXL_setA(mLayer, ccp(0, 0))
    self.fightLayer:addChild(mLayer,3)
    if mtb and #mtb>0 then
        xxlMonsterMag:ins():makeMonster_save(mLayer, self.vo, mtb)
    else
        xxlMonsterMag:ins():makeMonster(mLayer, self.vo)
    end
    self.mLayer=mLayer
end

function xxlFightSceneDialog:initSolider(stb)
    local sLayer=XXL_getLayer()
    XXL_setP(sLayer, ccp(0, 0))
    XXL_setA(sLayer, ccp(0, 0))
    self.fightLayer:addChild(sLayer,3)
    if stb and #stb>0 then
        xxlSoliderMag:ins():makeSolider_save(sLayer, self.vo, self.layerNum, stb)
    else
        xxlSoliderMag:ins():makeSolider(sLayer, self.vo, self.layerNum)
    end
    self.sLayer=sLayer
end

function xxlFightSceneDialog:initItem()
    local itemTb=xxlMag:ins():getItemTb()
    local sxTb={G_SW*0.25, G_SW*0.5, G_SW*0.75}
    local posY=220
    local function useItemHandler(idx)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.sxrpg then
                xxlMag:ins():updateData(sData.data.sxrpg)
                
                local itemTb=sData.data.sxrpg.props
                self.itemLbTb[idx]:setString("x"..itemTb[idx])
                if idx==1 then
                    xxlFightSceneMag:ins():useItemEff1(self.effLayer)
                elseif idx==2 then
                    xxlFightSceneMag:ins():useItemEff2()
                elseif idx==3 then
                    xxlFightSceneMag:ins():useItemEff3(self.effLayer)
                end
            end
        end
        local itemTb=xxlMag:ins():getItemTb()
        if itemTb[idx]>0 then
            socketHelper:sxrpg_useprops(idx, 1, realSwitchSubTab)
        end
    end
    for k,v in pairs(itemTb) do
        local bkg=XXL_getBtn(self.fightLayer, self.layerNum, ccp(sxTb[k], posY), "", "xxl_p_useItemBkg.png", "xxl_p_useItemBkg.png", useItemHandler, {anchorCcp=ccp(0.5,0.5), childNum=2, tag=k})
        if v>0 then
            XXL_getSp(bkg, XXL_getCenterP(bkg), "xxl_p_useItem"..k..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            self.itemLbTb[k]=XXL_getLb(bkg, ccp(XXL_getW(bkg), 10), "x"..itemTb[k], 22, {anchorCcp=ccp(0.5,0.5), childNum=3})
        end
    end
end

function xxlFightSceneDialog:initCell(ctb)
    local sy=G_is5x(320, 235)
    local mapLayer=XXL_getLayer()
    XXL_setP(mapLayer, ccp(0, sy))
    XXL_setA(mapLayer, ccp(0, 0))
    self.fightLayer:addChild(mapLayer,1)
    
    if ctb and #ctb>0 then
        xxlCellMag:ins():initMap(mapLayer, self.layerNum, sy, self.vo, ctb)
    else
        xxlCellMag:ins():initMap(mapLayer, self.layerNum, sy, self.vo)
    end
    self.mapLayer=mapLayer
end

function xxlFightSceneDialog:tick()
    xxlCellMag:ins():tick()
end

function xxlFightSceneDialog:dispose()
    
    xxlMag:ins().fhNum=0
    
    eventDispatcher:removeEventListener("Event_xxl_fight_nextChapter",self.nextChapterHandler)
    xxlCellMag:ins():dispose()
    xxlMonsterMag:ins():dispose()
    xxlSoliderMag:ins():dispose()
    xxlFightSceneMag:ins():dispose()

    self.bgLayer:removeAllChildrenWithCleanup(true)
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self=nil


    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlMap.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlMap.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlFightScene.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlFightScene.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff2.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff2.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff3.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff3.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff4.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff4.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff5.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff5.png")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlEff6.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/xxl/xxlEff6.png")

end




