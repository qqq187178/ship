--下载的文件解密luaL_loadfile
function __G__TRACKBACK__(msg)
    -- if debug and debug.traceback then
    --     local str="ERROR".."\n\n\n<<<<<<"..G_getAllOpenDialogName().."\n\n\n>>>>>>"..debug.traceback()
    --     G_BuglyLog(str)
    -- end
    msg = tostring(msg)
    local traceStr = debug.traceback()
    deviceHelper:luaPrint("---__G__TRACKBACK__ start-------------------------------------")
    deviceHelper:luaPrint("LUA ERROR: " .. msg .. "\n")
    print("LUA ERROR: " .. msg .. "\n")
    print(traceStr)
    deviceHelper:luaPrint(traceStr)
    deviceHelper:luaPrint("----__G__TRACKBACK__ end ------------------------------------")
    --只有测试服才弹出错误面板
    if CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")==1 or PlatformManage:shared():getPlatformType()=="0" then
        require "luascript/script/componet/smallDialog"
        smallDialog:showTableViewSure("PanelHeaderPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),"错误","LUA ERROR: " .. msg .. "\n" .. traceStr,true,3)
    end
    if statisticsHelper~=nil then
        statisticsHelper:clientErr(msg .. traceStr)
    end
end



local function  main()
    print("开始加载lua")
      -- avoid memory leak
    collectgarbage("setpause", 100)
    collectgarbage("setstepmul", 5000)

    -- CCTexture2D::setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444);
    -- CCTexture2D::setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444);
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("scene/boardUI.plist");
    require "luascript/script/game/base"
    require "luascript/script/config/platconfig/platCfg"
    require "luascript/script/global/kgCfg"
    require "luascript/script/global/global"
    require "luascript/script/global/global2"
    require "luascript/script/global/globoalUI"
    require "luascript/script/global/mathUtils"
    require "luascript/script/global/quickCoder"
    require "luascript/script/global/effMag"
    require "luascript/script/global/func"
    require "luascript/script/global/globalAddEffect"
    require "luascript/script/global/globalFight"
    require "luascript/script/global/gotoMag"
    require "luascript/script/global/glboalSetTank"
    require "luascript/script/global/gerEvent"
    require "luascript/script/global/mathUtils"
    require "luascript/script/global/timeUtils"
    require "luascript/script/global/gerUtils"
    require "luascript/script/global/platFormUtils"
    -- ai部队
    require "luascript/script/game/module/aiTroops/vo/aiTroopsVo"
    require "luascript/script/game/module/aiTroops/vo/aiTroopsVoApi"
    require "luascript/script/game/module/aiTroops/vo/aiVo"
    require "luascript/script/game/module/aiTroops/vo/aiTroopsFleetVoApi"
    require "luascript/script/game/module/aiTroops/vo/aiTroopsGlobal"
    require "luascript/script/game/module/aiTroops/aiTroopsCfg"

    require "luascript/script/game/gamemodel/infoStation/infoStationVoApi"
    require "luascript/script/game/gamemodel/activity/acYlcVoApi"

    
    require "luascript/script/game/towerDefense/core/TDSoundMag"
    require "luascript/script/game/towerDefense/ui/TDGuideMgr"
    require "luascript/script/game/towerDefense/ui/TDSelectChapterVoApi"
    require "luascript/script/game/towerDefense/core/TDMapSceneVoApi"
    require "luascript/script/game/towerDefense/mapData/towerDefenceCfg"

    require "luascript/script/game/gamemodel/receiveReward/receiverewardVoApi"

    -- buff
    require "luascript/script/config/gameconfig/zgmatchCfg"
    require "luascript/script/config/gameconfig/hxbuffCfg"

    require "luascript/script/config/language/languageManager"
    languageManager:init()

    if  G_curPlatName()=="9002002" then
      CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime","true")
      CCUserDefault:sharedUserDefault():flush()
    else
      CCUserDefault:sharedUserDefault():setStringForKey("getlocal_iphoneX_deltaTime","1")
      CCUserDefault:sharedUserDefault():flush()
    end

-- getNewCn()
-- do return end
    local winSize = CCDirector:sharedDirector():getWinSize();
    local Scene =CCDirector:sharedDirector():getRunningScene();
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local delay= CCDelayTime:create(0.1)
    local function touch( ... )
      -- body
    end
    local bgSp=LuaCCSprite:createWithFileName("scene/lodingxin.jpg",touch);
    bgSp:setIsSallow(true)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setPosition(Scene:getContentSize().width/2,Scene:getContentSize().height/2)
    Scene:addChild(bgSp,5)
    --bgSp:setTouchPriority(-21);

    if G_isKakao()==true then
      local koIcon=CCSprite:create("koimage/koIcon.png");
      koIcon:setPosition(Scene:getContentSize().width,Scene:getContentSize().height)
      koIcon:setAnchorPoint(ccp(1,1))
      koIcon:setScale(0.4)
      Scene:addChild(koIcon,5)
    end

      local function getLoadingProgressAndBg()
          local loadingProgress = nil
          local loadingBg = nil
          local loadShipSp = nil
          local tmpTb = {}
          tmpTb["action"] = "useNewLoading"
          local cjson = G_Json.encode(tmpTb)
          local ret = G_accessCPlusFunction(cjson)
          if ret == "1" then
              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("start_use_img/start_use_img.plist")
              loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("updateLoadingBar.png"))
              loadingBg = CCSprite:createWithSpriteFrameName("updateLoadingBg.png")
              loadShipSp = CCSprite:createWithSpriteFrameName("loadingBar_ship.png")
          else
              loadingProgress = CCProgressTimer:create(CCSprite:create("public/tankLoadingBar.png"))
              loadingBg = CCSprite:create("public/tankLoadingBg.png")
          end

          return loadingProgress, loadingBg, loadShipSp
      end

      local loadingProgress, loadingBg, loadShipSp = getLoadingProgressAndBg()

      loadingProgress:setType(kCCProgressTimerTypeBar);
      loadingProgress:setMidpoint(ccp(0,0));
      loadingProgress:setBarChangeRate(ccp(1,0));
      loadingProgress:setAnchorPoint(ccp(0.5,0.5));
      loadingProgress:setPercentage(5);
      loadingProgress:setPosition(ccp(winSize.width/2, (bgSp:getContentSize().height - winSize.height)/2 + 150));
      bgSp:addChild(loadingProgress,5)
      -- loadingProgress:setVisible(false)
      
      loadingBg:setAnchorPoint(ccp(0.5,0.5));
      loadingBg:setPosition(ccp(winSize.width/2, (bgSp:getContentSize().height - winSize.height)/2 + 150));
      bgSp:addChild(loadingBg,4);

      if loadShipSp then -- 小船动画

          loadShipSp:setAnchorPoint(ccp(0.5,0.22))
          loadShipSp:setPosition(loadingProgress:getPositionX() - loadingProgress:getContentSize().width*0.5, loadingProgress:getPositionY())
          bgSp:addChild(loadShipSp,6)

          local loadShipActionSp = CCSprite:createWithSpriteFrameName("loadingBar_shipAction1.png")
          loadShipActionSp:setPosition(getCenterPoint(loadShipSp))
          loadShipSp:addChild(loadShipActionSp)
          G_setBlendFunc(loadShipActionSp, GL_SRC_ALPHA, GL_ONE)
          local shipBgAction = G_getImageSequenceAnimate("loadingBar_shipAction", 1, 15, 0.07, true)
          loadShipActionSp:runAction(shipBgAction)
      end

      -- loadingBg:setVisible(false)
      local loadingLb = GetTTFLabel("6%",G_getLS(22,18))
      loadingLb:setAnchorPoint(ccp(0.5,0.5))
      loadingLb:setPosition(winSize.width/2, (bgSp:getContentSize().height - winSize.height)/2 + 150)
      bgSp:addChild(loadingLb,6)
      loadingLb:setVisible(false)

      local lb=GetTTFLabel(getlocal("game_Updating"),G_getLS(22,18))
      lb:setAnchorPoint(ccp(0.5,0.5))
      lb:setPosition(ccp(winSize.width/2,(bgSp:getContentSize().height - winSize.height)/2 + 110))
      bgSp:addChild(lb,6)

      ----[[ --添加随机变换文字机制
      local indexTb = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19}
      local selectIndex = math.random(1,SizeOfTable(indexTb))
      local loadIndex = indexTb[selectIndex]
      table.remove(indexTb,selectIndex)
      local upLb=GetTTFLabelWrap(getlocal("loadLuaTip"..loadIndex),G_getLS(22,18),CCSizeMake(winSize.width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
      local upLb2 = GetTTFLabel(getlocal("loadLuaTip"..loadIndex),G_getLS(22,18))
      upLb:setColor(ccc3(205,253,255))
      upLb2:setColor(ccc3(205,253,255))
      local upBg = LuaCCScale9Sprite:create("public/loadingTipBg.png",CCRect(0, 0, 24, 24),CCRect(11, 11, 2, 2),function()end)
      local bgWidth = winSize.width
      
      upBg:setOpacity(180)
      upBg:setContentSize(CCSizeMake(winSize.width,140))
      upBg:setAnchorPoint(ccp(0.5, 1))
      upBg:setPosition(winSize.width/2,(bgSp:getContentSize().height - winSize.height)/2 + 220)
      bgSp:addChild(upBg,3)

      upLb:setAnchorPoint(ccp(0.5,1))
      upLb:setPosition(upBg:getContentSize().width / 2, upBg:getContentSize().height - 2)
      upBg:addChild(upLb)
      local function loadTickHandler()
          if SizeOfTable(indexTb) == 0 then
             indexTb = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19}
             for k,v in pairs(indexTb) do
                if v == loadIndex then
                    table.remove(indexTb,k)--重新开始后先删除之前选中的，避免重复
                end
             end
          end

          selectIndex = math.random(1,SizeOfTable(indexTb))
          loadIndex = indexTb[selectIndex]
          table.remove(indexTb,selectIndex)
          upLb:setString(getlocal("loadLuaTip"..loadIndex))
          upLb2 = GetTTFLabel(getlocal("loadLuaTip"..loadIndex),25)
          
          if upLb2:getContentSize().width + 20 < winSize.width then
              bgWidth = upLb2:getContentSize().width + 6
          else
              bgWidth = winSize.width - 14
          end
          -- upBg:setContentSize(CCSizeMake(bgWidth,upLb:getContentSize().height + 6))
          -- upLb:setPosition(getCenterPoint(upBg))
          upLb:setPosition(upBg:getContentSize().width / 2, upBg:getContentSize().height - 2)
      end
      local loadTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loadTickHandler,3.5,false)
      --]]
      local function require14( ... )
        --删除随机变换文字机制
        if loadTimer~=nil then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(loadTimer)
        end

        if PlatformManage~=nil then
              if platCfg.platCfgGameLogoSingleFile[G_curPlatName()]==nil then
                  --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(G_LogoImage)
              end
          end
          G_sendGerEvent("e4")
            deviceHelper:luaPrint("加载完lua")
                             local tmpTb={}
                        tmpTb["action"]="recordUserStep"
                        tmpTb["parms"]={}
                        tmpTb["parms"]["step"]="5"
                        tmpTb["parms"]["create_time"]=""
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
             

          local tmpTbGetChannel={}
          tmpTbGetChannel["action"]="getChannel"
          local cjsonGetChannel=G_Json.encode(tmpTbGetChannel)
          local thechannelid = G_accessCPlusFunction(cjsonGetChannel)
          local theplatformname =  G_curPlatName()
          if thechannelid ~="" and thechannelid ~=nil then
              if platCfg.platCfgGameLogoSingleFile~=nil then
                  if platCfg.platCfgGameLogoSingleFile[theplatformname.."_"..thechannelid]~=nil then
                      platCfg.platCfgGameLogoSingleFile[theplatformname] =  platCfg.platCfgGameLogoSingleFile[theplatformname.."_"..thechannelid]
                  end
              else
                  if platCfg.platCfgGameLogo[theplatformname.."_"..thechannelid]~=nil then
                      platCfg.platCfgGameLogo[theplatformname] =  platCfg.platCfgGameLogo[theplatformname.."_"..thechannelid]
                  end
              end
          end
--[[
          local tmpTb={}
          tmpTb["action"]="luaLoadFinish"
          tmpTb["parms"]={}
          local cjson=G_Json.encode(tmpTb)
          G_accessCPlusFunction(cjson)

           math.randomseed(os.time())
           for i=1,50 do
               math.random()
           end
--]]
          G_initAllServer()
          global.exitForAndroidFlag=0
          loginScene:showLoginScene()
          loginScene:initTick()


      end
        local function require13( ... )

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newUI_main_2022.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newUI_main_2022_highBg.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist1.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist2.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist3.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist4.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist5.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist6.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/startGamePlist1/startGamePlist7.plist")
          
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acLhlj/acLhlj_propIcon.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newPropBox.plist")



          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hcgc/hggcImg.plist")


          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newui_common.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newUI_tech.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achievementEff.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achievementEff/achievementEff2.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achievementEff/achievementEff3.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/commonImages.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newUI_guideFlicker.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newUI_guideGlow.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warDirector/warDirectorCommonImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newUI_guideFlicker.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI2/newUI_guideGlow.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/armyUniform/armyUniformCommon1.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/armyUniformCommon2.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/armyUniformCommon3.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boatRace/boatSkin/boatSkinIconImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boatRace/boatSkin/boatSkinIconImage1.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boatRace/boatSkin/boatSkinIconImage2.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boatRace/boatSkin/boatSkinIconImage3.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/boatRace/boatRaceCommonImage1.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/homeBuildingNew2.plist")
          -- 飞艇相关
          -- for idx = 1, 7 do
          --   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShip/arpl_ship"..idx..".plist")
          --   if idx == 1 or idx == 6 or idx == 7 then
          --       CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShip/arpl_shipPropellerImage"..idx..".plist")
          --   end
          -- end

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShip/arpl_shipUniversalImage1.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/warAirShipIcon.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/warAirShipIcon2.plist")

          -- 异星战略
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienArms/alienArmsCommonImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienArms/alienArmsCommonImage2.plist")

          --指挥官徽章
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/medal/medalImages.plist")

          --战术组件
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tactical/tacticalImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tactical/tacLotteryImage.plist")
          
          --新版小助手
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/littleHelper/littleHelperImage.plist")
          --战机过载
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/planeOLimages.plist")
          --配件显示优化
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImageNew.plist")

          -- 配件的图
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
          
          -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage2.plist")
          CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
          
          -- 天梯
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ladder/ladderImage.plist")

          -- 将领二次授勋添加的全局plist
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroCommonImage.plist")

          -- 头像特效
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoEff.plist") -- 头像特效

          -- 将领副官相关图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/hero_adjutant_icon.plist")

          -- 远洋出征 公共图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/oceanExpedition/oceanExpeditionCommonImage.plist")

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/seMasterImages.plist")
          -- 超时空补给舰图片(图片不多，并且部分需要全局加载的也有1024了，遂全放在一个1024的plist)
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tender/tenderCommonImage.plist")

          --mainui加新按钮
            -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/settingBtn_other.plist")
          -- 大飞机公共图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/planeCommonImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/planeSkillImages.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/plane/planeSkillIconImage.plist")

          --新的技能图标
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newSkillIcons.plist")
        	--新的VIP图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/Vip_newImage.plist")

          -- 异星宝石 公共图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneCommonImage.plist")

          -- 军团建设 全局加载
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage3.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainBuild.plist")

          -- 配件科技新添加新道具
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryTechPropIcon.plist")
          -- 配件科技新添加技能
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryNewSkill.plist")

          --新版奖励提示
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newTipImage.plist")

          -- 天梯榜兑换券
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ladder/ladderCoinIcon.plist")

          --道具展示放大镜效果
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/datebaseShow.plist")

          -- 军团boss宝箱与进度条
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceBoss/allianceBossImage.plist")

          --加速道具
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/speedUpProp/speedUpPropImage.plist")

          -- 军团徽记
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceFlag/allianceFlagImage.plist")

          -- 装甲矩阵公用
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/armorMatrix/armorMatrixCommon.plist")

          -- 红包优化图片
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/new_red_bag_icon.plist")
          --异星武器
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponIcons.plist")
          --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponIcons2.plist")
          --将领装备
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroequip/heroEquipImage.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroequip/heroEquipPropImage.plist") 


          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroMain.plist")


          -- 军团协助
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newUI_image/allianceHelpImage.plist")
          --叛军/海盗相关ui
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/rebel/rebelImage.plist")
          -- 异星科技
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienTech/alien_tech_common.plist")
          -- 名将试炼
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroTrialImage.plist")
          -- 新版布阵界面
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_3.plist")
          -- 超级武器的建筑
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_7.plist")
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_6.plist")
          -- 红包icon
          -- 放到道具图标里了
          -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/icon_red_bag.plist")
          -- 军旅宿舍
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dormitory/dormitoryIcon.plist")

        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/invader/invaderImages.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/ChatUiNew.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newUI_image/newUI_task_image.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI/newVipImage_daily.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI/newVipImage_animation.plist")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI/newVipImage.plist")

        -- 战争传记卡片图片
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warTale/warTaleCard.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newUI_troops/newUI_troops.plist")
        
        if  G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
            if G_getCurChoseLanguage()=="ru" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ru/chageImage_ru.plist")
            end
        elseif G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
            if G_getCurChoseLanguage()=="in" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("in/chageImage_ru.plist")
            end
        end

        -- 新世界基地建筑
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBuild/newBuild_world_base.plist")
        -- 新建筑  远洋中心
        --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBuild/newBuild_ocean_center.plist")

        -- 新军团战的图片
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2Common.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/chat_look_image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/chat_look_image2.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(G_VSAnimation)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(G_TankBulletSrc)
        
        --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarCommon.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/goldmine/goldmineImages.plist")
        loadingProgress:setPercentage(100)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.95)
        end
        loadingLb:setString("100%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require14)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)

      end 
            local function require12( ... )
        -- 2015.12.31 修改图片：聊天发送按钮，资源信息框的进度条，个人跨服战的icon
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_server_war_common.plist")
        print("加载新版ui")
        -- 判断是否是压缩过图片的安装包
        -- 新的资源道具icon图片
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newIcon/newIcon_resource.plist")
        if G_curPlatName()=="0" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/levelupImage_movga.plist")
        end
        if G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
            if G_getCurChoseLanguage()=="en" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/levelUpImage_en.plist")
            elseif G_getCurChoseLanguage()=="tw" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/levelupImage_tw.plist")
            end
        end
        if G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008"  or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036"  then
                if G_getCurChoseLanguage()=="tw" then
                    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("efuntw/levelupImage_tw.plist")
                end
        end
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/old_main_ui_image_3.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/old_main_ui_image_1.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/old_main_ui_image_2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/old_main_ui_image_4.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnim.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnim2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildingAnim3.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/homeBuilding.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/homeBuilding2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/homeBuilding3.plist")
		    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/homeBuildingNew.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/mainIconNew.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/mainUIImageNew1.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newTopImages.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/mainUIImageNew2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/storyImage.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/loading_new_image.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/loading_circle_rotate.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/levelUpImage.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/newUI/matouAndPu.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDw2021/dw2021flicker.plist")

        -- 新的角色等级提升特效
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newPlayerLevelUpImage.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newPlayerLevelUpImage1.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/homeBuilding/seaWave.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/newIconImage2.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/mecha/mechaImage_common.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/mecha/mechaImage_common2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tradeWar/tradeWarCommonImage.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/relic/relicIconImage1.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warLand/warLandIconImage.plist")

        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        loadingProgress:setPercentage(90)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.85)
        end
        loadingLb:setString("92%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require13)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end 
    local function require11( ... )--2.5秒
              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/battle_result_image_new.plist")
              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/battle_result_image.plist")
              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_game_better_image.plist")
              CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/game_better_image.plist")
        print("加载资源")
       CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_online_reward.plist")
        
     if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9999999" or G_curPlatName()=="9005047" then
        if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/de_more_language_image.plist")
        elseif G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/en_more_language_image.plist")
        elseif G_getCurChoseLanguage()=="nl" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/nl_more_language_image.plist")
        elseif G_getCurChoseLanguage()=="fr" then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/fr2_more_language_image.plist")
        elseif G_getCurChoseLanguage()=="es" then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("movgade/es_more_language_image.plist")
        end
        
      end
      if G_curPlatName()=="9006001" or G_curPlatName()=="9006002" or  G_curPlatName()=="9999999" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/facebook_btn_image.plist")
        if G_getCurChoseLanguage()=="fr" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("fr/fr_more_language_image.plist")
        end
        
      end
      if G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023"  then

        if G_getCurChoseLanguage()=="ja" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ja/ja_more_language_image.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ja/playerPhoto_ja.plist")
        end
      end
      
      if G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/facebook_btn_image.plist")
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/en_more_language_image.plist")
        elseif G_getCurChoseLanguage()=="thai" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("dny/thai_more_language_image.plist")
        end
      end
        
    if G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
        if G_getCurChoseLanguage()=="en" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("na/na_more_language_image.plist")
        end
      end
      
      if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        if G_getCurChoseLanguage()=="ar" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/ar_more_language_image.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/playerPhoto_ar.plist")
        end
      end
      
      if  G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004018" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then

          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("efuntw/new_photo_image.plist")

      end
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow1.plist")
      CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow2.plist")
      if G_getCurChoseLanguage()=="tw" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/prop_icon_tw.plist")
      end
    --道具图标
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/prop_icon_1.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/prop_icon_2.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/prop_icon_3.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/shipFormation/sfMergeGem.plist")

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon.plist") -- 内政官道具图标

        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tankAdventure/tankAdventure_itemPic1.plist") -- 内政官道具图标
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/tankAdventure/tankAdventure_itemPic2.plist") -- 内政官道具图标

      if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005"  then
        if G_getCurChoseLanguage()=="ru" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ru/ru_more_language_image.plist")
        end
      end
      
      if G_curPlatName()=="9011001" or G_curPlatName()=="9011002" or G_curPlatName()=="9011003" or G_curPlatName()=="9011004" or G_curPlatName()=="9011005" or G_curPlatName()=="9011006" then
        if G_getCurChoseLanguage()=="ko" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("koimage/ko_more_language_image.plist")
        end
      end

    if G_curPlatName()=="9014001" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005" then
        if G_getCurChoseLanguage()=="in" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("in/in_more_language_image.plist")
        end
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/setting_facebook_btn.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/icon/item_new_icon_image.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/icon/propBoxPng.plist")

  -- 主界面UI
 CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/createNameImg.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow3.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow4.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow5.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow6.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/boatHasShadow7.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/iconAndBoatImage.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/iconAndBoatImage2.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/iconAndBoatImage3.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/newUiImages.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/image_for_version_70.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto2.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto3.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto4.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto5.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhoto6.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/skinAndPhotoAdded.plist")
  
  -- 主界面icon
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/old_image_public.plist")
   --主界面附加资源
   -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
   -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/bagImage.plist")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acCommon.plist")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/mainUi_otherImg.plist")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/mainUi_otherImg2.plist")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/mainUi_otherImg3.plist")
   
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops.plist")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/aiTroops/aiTroops2.plist")
   CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
   CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/mainUi_otherImg4.plist")

   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/buildSkinCommon.plist")

   -- 欧米伽小队图集
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/omegaTeam/omegaTeam.plist")

   -- 将领头像图集3
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons3.plist")
   
   -- 基地围墙
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/baseWallEffect/baseWall.plist")

   loadingProgress:setPercentage(80)
    if loadShipSp then
        loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.75)
    end
   loadingLb:setString("77%")
   loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require12)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
  

          --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(G_CloudSrc)
 
      end
       local function require10( ... )--1秒
       require "luascript/script/game/gamemodel/fightCompensate/fightCompensateVoApi"
       require "luascript/script/componet/customEditBox"
       require "luascript/script/componet/customEditBoxForShip"
        require "luascript/script/componet/eventDispatcher"
        require "luascript/script/componet/spriteController"
        require "luascript/script/netapi/json"
        require "luascript/script/netapi/socketHelper"
        require "luascript/script/netapi/socketHelper3"
        require "luascript/script/netapi/url"
        require "luascript/script/game/scene/scene/sceneController"
        require "luascript/script/game/scene/scene/battleScene"
        require "luascript/script/game/scene/scene/battleSceneUtils"
        -- require "luascript/script/game/newguid/newGuidMgr"
        require "luascript/script/game/newguid/accessoryGuideMgr" -- todo
        require "luascript/script/netapi/statisticsHelper"
        require "luascript/script/config/gameconfig/serverWarPersonalCfg"
        require "luascript/script/config/gameconfig/platFormCfg"
        require "luascript/script/game/gamemodel/vip/vipVoApi"
        require "luascript/script/game/gamemodel/expedition/expeditionVoApi"
        require "luascript/script/game/gamemodel/dailyActivity/dailyActivityVoApi"
        require "luascript/script/game/newguid/guidMgrForTip"
        require "luascript/script/game/gamemodel/nearSearch/nearSearchVoApi"
        require "luascript/script/game/gamemodel/alienMines/alienMinesVoApi"
        require "luascript/script/game/gamemodel/alienMines/alienMinesVo"
        require "luascript/script/game/gamemodel/alienMines/alienMinesEmailVoApi"
        require "luascript/script/game/gamemodel/alienMines/alienMinesEmailVo"
        require "luascript/script/game/gamemodel/alienMines/alienMinesReportVoApi"
        require "luascript/script/game/gamemodel/alienMines/alienMinesEnemyInfoVo"
        require "luascript/script/game/gamemodel/alienMines/alienMinesEnemyInfoVoApi"

        require"luascript/script/componet/commonDialogSideTab"
        require"luascript/script/game/gamemodel/activity/acFFAcVoApi"
        require"luascript/script/game/scene/gamedialog/activityAndNote/acFFAcDialog"

        require "luascript/script/game/gamemodel/activity/acLldjVoApi"

        -- 区域战---------------------------------------------------------
        require "luascript/script/game/gamemodel/localWar/localWarVoApi"
        require "luascript/script/netapi/socketHelper_2"
        require "luascript/script/config/gameconfig/localWarCfg"
        require "luascript/script/config/gameconfig/buffEffectCfg"
        require "luascript/script/config/gameconfig/zgmatchCfg"
        -----------------------------------------------------------------
        require "luascript/script/game/gamemodel/goldMine/goldMineVo"
        require "luascript/script/game/gamemodel/goldMine/goldMineVoApi"
        require "luascript/script/config/gameconfig/goldMineCfg"

        -- 超级装备--------------------------------------------------------
        require "luascript/script/game/gamemodel/superEquip/superEquipVoApi"
        -----------------------------------------------------------------
        require "luascript/script/config/gameconfig/rebelCfg"
        require "luascript/script/game/gamemodel/rebel/rebelVo"
        require "luascript/script/game/gamemodel/rebel/rebelVoApi"
        ------------------------------将领装备-----------------------------------
        require "luascript/script/config/gameconfig/equipCfg"
        require "luascript/script/config/gameconfig/hChallengeCfg"
        require "luascript/script/game/gamemodel/hero/heroEquipVo"
        require "luascript/script/game/gamemodel/hero/heroEquipVoApi"
        require "luascript/script/game/gamemodel/hero/heroEquipChallengeVo"
        require "luascript/script/game/gamemodel/hero/heroEquipChallengeVoApi"

        require "luascript/script/config/gameconfig/heroEquipAwakeShopCfg"

        -- 群雄争霸
        require "luascript/script/config/gameconfig/serverWarLocal/serverWarLocalCfg"
        require "luascript/script/game/gamemodel/serverWarLocal/serverWarLocalVoApi"
        
        -- 跨服大比拼
        require "luascript/script/game/gamemodel/specialActivity/specialActivityVoApi"
        require "luascript/script/game/gamemodel/serverCompetition/serverCompetitionVoApi"

        require "luascript/script/game/gamemodel/warStatue/warStatueVoApi"
        require "luascript/script/config/gameconfig/statueCfg"
        
        -- 协同指挥
        require "luascript/script/game/gamemodel/warStatue/coordinationCommandVoApi"
        require "luascript/script/config/gameconfig/coordinationCfg"


        -- 远洋出征
        require "luascript/script/game/gamemodel/oceanExpedition/oceanExpeditionVoApi"

        -- 伟大航线
        require "luascript/script/game/gamemodel/greatRoute/greatRouteVoApi"

        -- 资源战
        require "luascript/script/game/gamemodel/resourcesWar/resourcesWarVoApi"

        -- 佣兵挑战
        require "luascript/script/game/gamemodel/ybtz/ybtzVoApi"
        -- 间谍系统
        require "luascript/script/game/gamemodel/spy/spyVoApi"  
        -- 自定义活动组
        require "luascript/script/game/gamemodel/activity/zdyhdzVoApi"

        --战略中心
        require "luascript/script/game/gamemodel/strategyCenter/strategyCenterVoApi"
        --舰队编制
        require "luascript/script/game/gamemodel/shipFormation/shipFormationVoApi"
        require "luascript/script/game/gamemodel/shipFormation/shipArcVoApi"
        require "luascript/script/game/gamemodel/crazytank/crazytankMineVoApi"

        require "luascript/script/game/gamemodel/player/achievementVoApi"
        require "luascript/script/game/gamemodel/player/achievementSelectVoApi"
        require "luascript/script/game/gamemodel/littleHelper/littleHelperVoApi"

        require "luascript/script/game/gamemodel/medal/medalVoApi"

        require "luascript/script/game/gamemodel/invader/invaderVoApi"

        require "luascript/script/game/gamemodel/tactical/tacticalVoApi" 
        require "luascript/script/game/gamemodel/zjtz/zjtzVoApi"        

        require "luascript/script/game/gamemodel/championshipWar/championshipWarVoApi" 

        require "luascript/script/game/gamemodel/baseSkin/baseSkinVoApi" 
        require "luascript/script/game/gamemodel/baseSkin/baseWallVoApi"

        require "luascript/script/game/gamemodel/hcgc/hcgcVoApi"   
        require "luascript/script/game/gamemodel/hcgc/hcgcGuide"  

        require "luascript/script/game/gamemodel/dormitory/dormitoryVoApi"

        --海神雕像
        require "luascript/script/game/gamemodel/poseidon/poseidonVoApi"

        -- 负熵
        require "luascript/script/game/gamemodel/entropy/entropyVoApi" 
        require "luascript/script/config/gameconfig/entropyCfg"

        loadingProgress:setPercentage(70)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.65)
        end
        loadingLb:setString("69%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require11)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end
   local function require9( ... )
         require "luascript/script/game/gamemodel/bag/bagVoApi"
        require "luascript/script/game/gamemodel/task/taskVoApi"
        require "luascript/script/game/gamemodel/tank/tankVoApi"
        require "luascript/script/game/gamemodel/worldBases/worldBaseVo"
        require "luascript/script/game/gamemodel/worldBases/worldBaseVoApi"
        require "luascript/script/game/gamemodel/email/emailVoApi"
        require "luascript/script/game/gamemodel/enemy/enemyVoApi"
        require "luascript/script/game/gamemodel/activity/activityVoApi"
        require "luascript/script/game/gamemodel/arena/arenaVoApi"
        require "luascript/script/game/gamemodel/arena/arenaReportVoApi"
        require "luascript/script/game/gamemodel/note/noteVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceMemberVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceApplicantVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceSkillVoApi"
        require "luascript/script/game/gamemodel/friend/friendVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceEventVoApi"
        require "luascript/script/game/gamemodel/alliance/helpDefendVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceFubenVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceWarVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceWarRecordVoApi"
        require "luascript/script/game/gamemodel/serverWarPersonal/serverWarPersonalVoApi"
        require "luascript/script/game/gamemodel/serverWarTeam/serverWarTeamVoApi"
        require "luascript/script/game/gamemodel/worldWar/worldWarVoApi"
        require "luascript/script/game/gamemodel/hero/heroVo"
        require "luascript/script/game/gamemodel/hero/heroVoApi"
        require "luascript/script/game/gamemodel/hero/heroTrialVo"
        require "luascript/script/game/gamemodel/hero/heroTrialVoApi"
        require "luascript/script/game/gamemodel/alienTech/alienTechVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2CityVo"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2UserVo"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2Vo"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2VoApi"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2RecordVo"
        require "luascript/script/game/gamemodel/alliance/allianceWar2/allianceWar2RecordVoApi"

        require "luascript/script/game/gamemodel/alliance/allianceDomain/allianceDomainVoApi"
        loadingProgress:setPercentage(60)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.55)
        end
        loadingLb:setString("58%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require10)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end

      local function require8( ... )--2.3秒
        require "luascript/script/game/gamemodel/rank/rankVoApi"
        require "luascript/script/game/gamemodel/newGifts/newGiftsVoApi"
        require "luascript/script/game/gamemodel/player/playerVo"
        require "luascript/script/game/gamemodel/slot/buildingSlotVoApi"
        require "luascript/script/game/gamemodel/building/buildingVoApi"
        require "luascript/script/game/gamemodel/building/buildingClkApi"
        require "luascript/script/game/gamemodel/player/playerVoApi"
        require "luascript/script/game/gamemodel/skill/skillVoApi"
        require "luascript/script/game/gamemodel/technology/technologyVoApi"
        require "luascript/script/game/gamemodel/slot/technologySlotVoApi"
        require "luascript/script/game/gamemodel/slot/workShopSlotVoApi"
        require "luascript/script/game/gamemodel/slot/tankSlotVoApi"
        require "luascript/script/game/gamemodel/slot/tankUpgradeSlotVoApi"
        require "luascript/script/game/gamemodel/slot/attackTankSoltVoApi"
        require "luascript/script/game/gamemodel/slot/useItemSlotVoApi"
        require "luascript/script/game/gamemodel/daily/dailyVoApi"
        require "luascript/script/game/gamemodel/shop/shopVoApi"
        require "luascript/script/game/gamemodel/shop/allShopVoApi"
        require "luascript/script/game/gamemodel/boom/boomVo"
        require "luascript/script/game/gamemodel/boom/boomVoApi"
        require "luascript/script/game/gamemodel/kxdlljTD/kxdlljTDVoApi"

        -- 军团协助
        require "luascript/script/game/gamemodel/alliance/allianceHelpVo"
        require "luascript/script/game/gamemodel/alliance/allianceHelpEventVo"
        require "luascript/script/game/gamemodel/alliance/allianceHelpVoApi"

        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"

        require "luascript/script/game/gamemodel/dailyActivity/miniGameVoApi"

        require "luascript/script/game/gamemodel/activity/acGpsjVoApi"
        require "luascript/script/config/gameconfig/gpsjCfg"

        require "luascript/script/game/gamemodel/defenceEnemy/defenceEnemyVoApi"

        -- 欧米伽小队
        require "luascript/script/game/gamemodel/omegaTeam/omegaTeamVoApi"

        require "luascript/script/game/gamemodel/boatRace/boatRaceVoApi"
        require "luascript/script/game/gamemodel/boatRace/boatSkinVoApi"
        require "luascript/script/game/gamemodel/peakArena/peakArenaVoApi"
        require "luascript/script/game/gamemodel/towerMission/towerMissionVoApi"
        require "luascript/script/game/gamemodel/unionDrill/unionDrillVoApi"
        require "luascript/script/game/gamemodel/serverSeaWarTeam/serverSeaWarTeamVoApi"
        require "luascript/script/game/gamemodel/kingBattle/kingBattleVoApi"
        require "luascript/script/game/gamemodel/mecha/mechaVoApi"
        require "luascript/script/game/gamemodel/dockRefit/dockRefitVoApi"
        require "luascript/script/game/gamemodel/player/roleTitleVoApi"
        require "luascript/script/game/gamemodel/narrowBattle/narrowBattleVoApi"
        -- 赠送福袋 [2021/06/30 by wangdongqi]
        require "luascript/script/game/gamemodel/activity/acZsfdVoApi"

        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require9)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
        loadingProgress:setPercentage(50)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.45)
        end
        loadingLb:setString("50%")
      end
      local function require7( ... )
        require "luascript/script/config/gameconfig/audioCfg"
        require "luascript/script/config/serverconfig/serverCfg"
        require "luascript/script/config/gameconfig/alienTechCfg"
        require "luascript/script/config/gameconfig/alienShopCfg"
        require "luascript/script/game/scene/building/buildings"
        require "luascript/script/game/gamemodel/accessory/accessoryVoApi"
        require "luascript/script/game/gamemodel/accessory/reactorVoApi"
        require "luascript/script/game/gamemodel/report/reportVoApi"
        require "luascript/script/game/gamemodel/alliance/allianceShopVoApi"
        require "luascript/script/game/gamemodel/bookmark/bookmarkVoApi"
        require "luascript/script/game/gamemodel/chat/chatVoApi"
        require "luascript/script/game/gamemodel/chat/chatVoApi2"
        require "luascript/script/game/gamemodel/checkPoint/checkPointVoApi"
        require "luascript/script/game/gamemodel/checkPoint/elitePointVoApi"
        require "luascript/script/game/gamemodel/rewardCenter/rewardCenterVo"
        require "luascript/script/game/gamemodel/rewardCenter/rewardCenterVoApi"
        require "luascript/script/game/scene/gamedialog/rewardCenter/rewardCenterDialog"
        require "luascript/script/game/gamemodel/hero/heroAdjutantVoApi"
        require "luascript/script/config/gameconfig/ministerCfg"
        require "luascript/script/game/gamemodel/hero/heroMinisterVoApi"
        require "luascript/script/game/gamemodel/hero/heroMinisterVo"
        require "luascript/script/game/gamemodel/hero/heroCollegeVoApi"

        require "luascript/script/game/gamemodel/alienMonster/alienMonsterVoApi"
        require "luascript/script/game/gamemodel/armyUniform/armyUniformVoApi"

        require "luascript/script/game/gamemodel/warTale/warTaleVoApi"

        require "luascript/script/config/gameconfig/armyUniformMedalCfg"

        -- 军装制作技术
        require "luascript/script/game/gamemodel/armyUniform/armyUniformTechVoApi"
        -- 机甲领地玩法
        require "luascript/script/game/gamemodel/mechaGame/mechaGameVoApi"

        loadingProgress:setPercentage(45)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.4)
        end
        loadingLb:setString("45%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require8)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end

    local function require6( ... )
        require "luascript/script/config/gameconfig/heroCfg"
        require "luascript/script/config/gameconfig/heroFeatCfg"
        require "luascript/script/config/gameconfig/heroListCfg"
        require "luascript/script/config/gameconfig/heroSkillCfg"
        require "luascript/script/config/gameconfig/succinctCfg"
        require "luascript/script/config/gameconfig/buildingCueCfg"
        require "luascript/script/global/buildingCueMgr"
        require "luascript/script/config/gameconfig/alienWeaponCfg"
        require "luascript/script/config/gameconfig/alienWeaponTradingCfg"
        require "luascript/script/config/gameconfig/alienWeaponSecretSeaCfg"
        require "luascript/script/game/gamemodel/alienWeapon/alienWeaponVoApi"
        require "luascript/script/game/gamemodel/tradeWar/tradeWarVoApi"
        require "luascript/script/game/gamemodel/baseMove/baseMoveVoApi"
        require "luascript/script/game/gamemodel/alienWeapon/alienWeaponTradeVoApi"
        require "luascript/script/game/gamemodel/alienWeapon/alienWeaponExploreVoApi"
        require "luascript/script/game/gamemodel/alienWeapon/alienWeaponTradeReportVoApi"
        require "luascript/script/game/gamemodel/alienWeapon/alienWeaponRobReportVoApi"
        require "luascript/script/game/gamemodel/alienStone/alienWeaponStoneVoApi"

        require "luascript/script/config/gameconfig/armorCfg"
        require "luascript/script/game/gamemodel/armorMatrix/armorMatrixVo"
        require "luascript/script/game/gamemodel/armorMatrix/armorMatrixVoApi"

        require "luascript/script/config/gameconfig/allianceFlagCfg"
        require "luascript/script/game/gamemodel/allianceFlag/allianceFlagVo"
        require "luascript/script/game/gamemodel/allianceFlag/allianceFlagVoApi"
        require "luascript/script/game/gamemodel/allianceGift/allianceGiftVoApi"
        require "luascript/script/game/gamemodel/trioWar/trioWarVoApi"
        require "luascript/script/game/gamemodel/relic/relicVoApi"
        require "luascript/script/game/gamemodel/warLand/warLandVoApi"
          
         loadingProgress:setPercentage(40)
          if loadShipSp then
              loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.35)
          end
         loadingLb:setString("42%")
         loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require7)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)

      end
       local function require5( ... )
        require "luascript/script/config/gameconfig/localCfg"
        require "luascript/script/config/gameconfig/keyWordCfg"
        require "luascript/script/config/gameconfig/allianceSkillCfg"
        require "luascript/script/config/gameconfig/activityCfg"
        require "luascript/script/config/gameconfig/accessoryCfg"
        require "luascript/script/config/gameconfig/accessoryPosCfg"
        require "luascript/script/config/gameconfig/accessorytechCfg"
        require "luascript/script/config/gameconfig/allianceWarCfg"
        require "luascript/script/config/gameconfig/allianceWar2Cfg"
        require "luascript/script/config/gameconfig/arenaCfg"
        require "luascript/script/config/gameconfig/arenanpcCfg"
        
        require "luascript/script/global/jumpDialog"
        require "luascript/script/config/gameconfig/dailyNewsCfg"
        require "luascript/script/game/gamemodel/dailyNews/dailyNewsVo"
        require "luascript/script/game/gamemodel/dailyNews/dailyNewsVoApi"

        require "luascript/script/game/gamemodel/ydlb/ydlbVoApi"

        require "luascript/script/config/gameconfig/killRaceCfg"
        require "luascript/script/game/gamemodel/killRace/killRaceVoApi"
        require "luascript/script/game/gamemodel/plane/planeVoApi"
        require "luascript/script/game/gamemodel/plane/planeOverLoadVoApi"
        require "luascript/script/game/gamemodel/plane/planeZjgxVoApi"
        require "luascript/script/game/gamemodel/tender/tenderVoApi"
        require "luascript/script/game/gamemodel/tender/tenderTechVoApi"

        require "luascript/script/game/gamemodel/bestMixer/bestMixerVoApi"
        require "luascript/script/game/gamemodel/bestMixerNew/bestMixerNewVoApi"

        require "luascript/script/game/gamemodel/supplyShop/supplyShopVoApi"
        
        require "luascript/script/game/gamemodel/alienArms/alienArmsVoApi"

        require "luascript/script/game/gamemodel/warDirector/warDirectorVoApi"
        require "luascript/script/game/gamemodel/eliteShip/eliteShipVoApi"
        require "luascript/script/game/gamemodel/fireLand/fireLandVoApi"
        require "luascript/script/game/gamemodel/armyGather/armyGatherVoApi"
        require "luascript/script/game/gamemodel/domainTech/domainTechVoApi"

        require "luascript/script/game/gamemodel/platWar/platWarVoApi"
        require "luascript/script/game/gamemodel/crossDrill/crossDrillVoApi"
        require "luascript/script/config/gameconfig/airshipCfg"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipVoApi"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipHXVoApi"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipSkinVoApi"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipStrengApi"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipTroopsVoApi"
        require "luascript/script/game/gamemodel/warAirShip/warAirShipStoreVoApi"

        require "luascript/script/game/gamemodel/armyFormation/armyFormationVoApi"
        require "luascript/script/game/gamemodel/warTech/warTechVoApi"
        
        loadingProgress:setPercentage(35)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.3)
        end
        loadingLb:setString("36%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require6)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end
      local function require4( ... )
        require "luascript/script/config/gameconfig/taskCfg"
        require "luascript/script/config/gameconfig/buildingCfg"
        require "luascript/script/config/gameconfig/techCfg"
        require "luascript/script/config/gameconfig/tankCfg"
        require "luascript/script/config/gameconfig/propCfg"
        require "luascript/script/config/gameconfig/homeCfgNew"

        loadingProgress:setPercentage(30)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.25)
        end
        loadingLb:setString("32%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require5)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end
      local function require3( ... )--4.6秒
        require "luascript/script/config/gameconfig/allianceActiveCfg"
        require "luascript/script/config/gameconfig/playerCfg"
        require "luascript/script/config/gameconfig/playerSkillCfg"
        require "luascript/script/config/gameconfig/boomCfg"
        loadingProgress:setPercentage(25)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.2)
        end
        loadingLb:setString("26%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require4)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end
      local function require2( ... )
        if PlatformManage~=nil then--判断不同的平台 加载不同的loginScene-----0:appstore "1":快用 "qihoo":360平台 "2":yeahmobi "googleplay":googleplay

            if platCfg.platCfgLoginScene[G_curPlatName()]~=nil then
              require ("luascript/script/game/scene/scene/platformScene/"..platCfg.platCfgLoginScene[G_curPlatName()])
            else
              require "luascript/script/game/scene/scene/loginScene"
            end
        
        else
            require "luascript/script/game/scene/scene/loginScene"
        end

        require "luascript/script/game/scene/scene/mainLandScene"
        require "luascript/script/game/scene/scene/mainUI"
        
        require "luascript/script/game/scene/scene/portScene"
        require "luascript/script/game/scene/scene/worldScene"
        require "luascript/script/game/scene/scene/storyScene"
	      require "luascript/script/game/scene/scene/crazytankScene"

        loadingProgress:setPercentage(20)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.15)
        end
        loadingLb:setString("21%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require3)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end
    local function require1( ... )--2秒
        global.exitForAndroidFlag=1
        loadingProgress:setPercentage(7)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.02)
        end
        -- require "luascript/script/game/base"
        -- require "luascript/script/config/platconfig/platCfg"
        -- require "luascript/script/global/global"

  
          require "luascript/script/componet/smallDialog"
          require "luascript/script/componet/smallDialog2"
          require "luascript/script/componet/newSmallDialog"
          require "luascript/script/componet/commonDialog"
          require "luascript/script/game/scene/gamedialog/banSmallDialog"
          require "luascript/script/global/commonnSetTankDialog"

        loadingProgress:setPercentage(10)
        if loadShipSp then
            loadShipSp:setPositionX(loadingProgress:getPositionX() - loadingProgress:getContentSize().width / 2 + loadingProgress:getContentSize().width * 0.05)
        end
        loadingLb:setString("13%")
        loadingBg:stopAllActions()
        local callFunc=CCCallFunc:create(require2)
        local seq=CCSequence:createWithTwoActions(delay,callFunc)
        loadingBg:runAction(seq)
      end

      local callFunc=CCCallFunc:create(require1)
      local seq=CCSequence:createWithTwoActions(delay,callFunc)
      loadingBg:runAction(seq)
    
  end

xpcall(main, __G__TRACKBACK__) 
