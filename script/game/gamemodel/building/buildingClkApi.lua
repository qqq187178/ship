buildingClkApi={
}

function buildingClkApi:lvFun(bvo, layerNum, callFun)
    local function serverUpgrade(fn,data)
    		if base:checkServerData(data)==true then
            buildingVoApi:upgrade(bvo.id,bvo.type)
            buildingVoApi:refreshChapterTask(bvo.id, 1)
            print("dsljfldsjflsdjflds")
    		    callFun()
    		end
    end
    local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(bvo.id,bvo.type)
    if(checkResult==0)then
        socketHelper:upgradeBuild(bvo.id,bvo.type,serverUpgrade)
    elseif(checkResult==1 and G_vipQueueOpen())then
        local function onSpeed()
            socketHelper:upgradeBuild(bvo.id,bvo.type,serverUpgrade)
        end
        vipVoApi:showQueueFullDialog(1,layerNum+1,onSpeed)
    end
end

function buildingClkApi:cancleHandler(bvo, layerNum, callFun)
     PlayEffect(audioCfg.mouseClick)
     local function cancleUpgrade() 
        local function serverCancleUpgrade(fn,data)
            if base:checkServerData(data)==true then
                if buildingVoApi:cancleUpgradeBuild(bvo.id)==true then ----取消成功
                	callFun()
                end
            end
        end
        if buildingVoApi:checkCancleUpgradeBuildBeforeServer(bvo.id)==true then
            socketHelper:cancleUpgradeBuild(bvo.id,bvo.type,serverCancleUpgrade)
        end
     end
     local smallD=smallDialog:new()
     local contenStr
     if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
        contenStr = getlocal("BuildBoard_cancel_prompt")..getlocal("building_auto_upgrade_cancle")
     else
        contenStr = getlocal("BuildBoard_cancel_prompt")
     end
     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,layerNum+1)
end

function buildingClkApi:superHandler(bvo, layerNum, callFun, thisCls, isUseProp)
    PlayEffect(audioCfg.mouseClick)
    local function superUpgradeHandler()
        local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
        if bsv==nil then
            return
        end
        local function superUpgrade()
            local function serverSuperUpgrade(fn,data)
                if base:checkServerData(data)==true then
                    local cost,discount
                    local vo =activityVoApi:getActivityVo("speedupdisc")
                    if vo and activityVoApi:isStart(vo) then
                        local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                        if open and vo.currentCost>0 and vo.rand>0 then
                           cost = vo.currentCost
                           discount = vo.rand
                           vo:resetDiscountAndCost()
                        end
                    end 
                    
                    if buildingVoApi:superUpgradeBuild(bvo.id,cost,discount) then --加速成功
                        callFun(true)
                    end
                end
            end
            
            if buildingVoApi:checkSuperUpgradeBuildBeforeServer(bvo.id)==true then
                socketHelper:superUpgradeBuild(bvo.id,bvo.type,serverSuperUpgrade)
            end
        end
       
        --local leftTime=base.serverTime-bsv.st-tonumber(Split(buildingCfg[bvo.type].timeConsumeArray,",")[bvo.level+1])
        local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
        if leftTime>0 then
            local needGemsNum=math.max(0, TimeToGems(leftTime-playerVoApi:getFreeTime()))
            local needGems=getlocal("speedUp",{needGemsNum})
            if needGemsNum>playerVoApi:getGems() then --金币不足
              	GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+2,needGemsNum)
            else
              local addContent
              local vo =activityVoApi:getActivityVo("speedupdisc")
              if vo and activityVoApi:isStart(vo) then
                  local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                  if open and vo.speedup and vo.speedup["building"] then
                    local speedCfg = vo.speedup["building"]
                    addContent = getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                  end
              end

              local contenStr
              if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                  contenStr = needGems..getlocal("building_auto_upgrade_quick")
              else
                  contenStr = needGems
              end
              if addContent then
                  smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,addContent,nil,layerNum+2)
              else
                  smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,layerNum+2)
              end
            end
        end
    end

    --使用加速道具
    if base.speedUpPropSwitch == 1 and isUseProp==nil then
        if thisCls.speedUpSmallDialog ~= nil then
            thisCls.speedUpSmallDialog:close()
            thisCls.speedUpSmallDialog = nil
        end
        require "luascript/script/componet/speedUpPropSmallDialog"
        thisCls.speedUpSmallDialog=speedUpPropSmallDialog:new(1,bvo.id,superUpgradeHandler)
        thisCls.speedUpSmallDialog:init(layerNum+1)
    else
      	superUpgradeHandler()
    end
end

function buildingClkApi:freeAccHandler(bvo, callFun)
    PlayEffect(audioCfg.mouseClick)
    
    local function superUpgrade()
          local function serverSuperUpgrade(fn,data)
              if base:checkServerData(data)==true then  
                  if buildingVoApi:superUpgradeBuild(bvo.id) then --加速成功
                      if callFun then
                          callFun()
                      end
                  end
              end
          end
          
          if buildingVoApi:checkSuperUpgradeBuildBeforeServer(bvo.id)==true then
                socketHelper:freeUpgradeBuild(bvo.id,bvo.type,serverSuperUpgrade)
          end
    end
    local bsv=buildingSlotVoApi:getSlotByBid(bvo.id)
    if bsv==nil then
        return
    end
    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
    if leftTime and leftTime > 0 and leftTime<=playerVoApi:getFreeTime() then
        superUpgrade()
    end
end

function buildingClkApi:seekHelpHandler(bvo, layerNum, callFun)
    PlayEffect(audioCfg.mouseClick)

    local function helpCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.newhelp then
                allianceHelpVoApi:noticeOthersHelpMessage(sData)
                callFun(nil,true)
            end
        end
    end
    local leftTime=buildingVoApi:getUpgradeLeftTime(bvo.id)
    local buildingSlotVo=buildingSlotVoApi:getSlotByBid(bvo.id)
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance and leftTime and leftTime>0 and buildingSlotVo and buildingSlotVo.hid==nil then
        if base.fs==1 then
            local canSpeedTime=playerVoApi:getFreeTime()
            if leftTime>canSpeedTime then
                local bid=bvo.id
                local btype=bvo.type
                socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
            end
        else
            local bid=bvo.id
            local btype=bvo.type
            socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
        end
    end
end




























