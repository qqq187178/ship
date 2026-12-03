achievements=
{


    achievementsId={"CgkIxrz1vrgYEAIQAg","CgkIxrz1vrgYEAIQAw","CgkIxrz1vrgYEAIQBA","CgkIxrz1vrgYEAIQBQ","CgkIxrz1vrgYEAIQBg","CgkIxrz1vrgYEAIQBw","CgkIxrz1vrgYEAIQCA","CgkIxrz1vrgYEAIQCQ","CgkIxrz1vrgYEAIQCg","CgkIxrz1vrgYEAIQEQ","CgkIxrz1vrgYEAIQCw","CgkIxrz1vrgYEAIQDA","CgkIxrz1vrgYEAIQDQ","CgkIxrz1vrgYEAIQDg","CgkIxrz1vrgYEAIQDw","CgkIxrz1vrgYEAIQEA"},
}

-- 1,战争的号角：完成新手引导
-- 2.少尉：达到少尉的军衔；  3.上校：达到上校的的军衔；   4.上将：达到上将的军衔；   
-- 5.人物等级达到10级；   6.人物等级达到30级；   7.人物等级达到58级； 
-- 8.第一章获得全部48颗星；    9.第五章获得全部48颗星；     10.第十一章获得全部48颗星；
-- 11.军备达人1:在造船厂中解锁无畏级战列舰；   12.军备达人2:在造船厂中解锁声望级战列舰；  13.军备达人3:在造船厂中解锁约克镇级航空母舰；
-- 14.百万富翁：各种资源在同一时刻达到一百万；  15.千万富翁：各种资源在同一时刻达到一千万；  16.亿万富翁：各种资源同一时刻达到一亿

function achievements:clearAll()
    for k,v in pairs(self.achievementsId) do
        self:clearIsSendId(k)
    end
end

function achievements:getIsSendId(id)
    local isSend = false
    if CCUserDefault:sharedUserDefault():getIntegerForKey(self.achievementsId[id])==1 then
        isSend = true
    end
    return isSend
end

function achievements:setIsSendId(id)
    CCUserDefault:sharedUserDefault():setIntegerForKey(self.achievementsId[id],1)
end

function achievements:clearIsSendId(id)
    CCUserDefault:sharedUserDefault():setIntegerForKey(self.achievementsId[id],0)
end


function achievements:judgeAchievements()

    --完成新手引导成就
    if newGuidMgr:isNewGuiding()==false and self:getIsSendId(1)==false then
        self:sendAchievementsById(1)
        self:setIsSendId(1)
    end

    -- 达到少尉军衔
    if playerVoApi:getRank()>=6 and self:getIsSendId(2)==false then
        self:sendAchievementsById(2)
        self:setIsSendId(2)
    end

    -- 达到上校军衔
    if playerVoApi:getRank()>=11 and self:getIsSendId(3)==false then
        self:sendAchievementsById(3)
        self:setIsSendId(3)
    end

    -- 达到上将军衔
    if playerVoApi:getRank()>=14 and self:getIsSendId(4)==false then
        self:sendAchievementsById(4)
        self:setIsSendId(4)
    end
    --人物等级达到10级
    if playerVoApi:getPlayerLevel()>=10 and self:getIsSendId(5)==false then
        self:sendAchievementsById(5)
        self:setIsSendId(5)
    end
    --人物等级达到30级
    if playerVoApi:getPlayerLevel()>=30 and self:getIsSendId(6)==false then
        self:sendAchievementsById(6)
        self:setIsSendId(6)
    end
    --人物等级达到58级
    if playerVoApi:getPlayerLevel()>=58 and self:getIsSendId(7)==false then
        self:sendAchievementsById(7)
        self:setIsSendId(7)
    end

    --关卡1 48颗星星
    if checkPointVoApi:getOneChapterStarNum(1)==48 and self:getIsSendId(8)==false then
        self:sendAchievementsById(8)
        self:setIsSendId(8)
    end
    --关卡5 48颗星星
    if checkPointVoApi:getOneChapterStarNum(5)==48 and self:getIsSendId(9)==false then
        self:sendAchievementsById(9)
        self:setIsSendId(9)
    end

    --关卡11 48颗星星
    if checkPointVoApi:getOneChapterStarNum(11)==48 and self:getIsSendId(10)==false then
        self:sendAchievementsById(10)
        self:setIsSendId(10)
    end

    if self:tankLvIsGet(37) and self:getIsSendId(11)==false then
        self:sendAchievementsById(11)
        self:setIsSendId(11)
    end 

    if self:tankLvIsGet(49) and self:getIsSendId(12)==false then
        self:sendAchievementsById(12)
        self:setIsSendId(12)
    end 

    if self:tankLvIsGet(58) and self:getIsSendId(13)==false then
        self:sendAchievementsById(13)
        self:setIsSendId(13)
    end 


    if self:resIsGetLimit(1000000) and self:getIsSendId(14)==false then
        self:sendAchievementsById(14)
        self:setIsSendId(14)
    end

    if self:resIsGetLimit(10000000) and self:getIsSendId(15)==false then
        self:sendAchievementsById(15)
        self:setIsSendId(15)
    end

    if self:resIsGetLimit(100000000) and self:getIsSendId(16)==false then
        self:sendAchievementsById(16)
        self:setIsSendId(16)
    end



end


-- 11.军备达人1:在造船厂中解锁无畏级战列舰；   12.军备达人2:在造船厂中解锁声望级战列舰；  13.军备达人3:在造船厂中解锁约克镇级航空母舰；

function achievements:tankLvIsGet(lv)
    local isLimit = false
    local buildingVo1=buildingVoApi:getBuildiingVoByBId(11)
    local buildingVo2=buildingVoApi:getBuildiingVoByBId(12)

    if buildingVo1.level>=lv or buildingVo2.level>=lv then
        isLimit=true
    end
    return isLimit
end

-- 14.百万富翁：各种资源在同一时刻达到一百万；  15.千万富翁：各种资源在同一时刻达到一千万；  16.亿万富翁：各种资源同一时刻达到一亿

function achievements:resIsGetLimit(num)
   local isLimit = false
   if playerVoApi:getR1()>=num and playerVoApi:getR2()>=num and playerVoApi:getR3()>=num and playerVoApi:getR4()>=num and playerVoApi:getGold()>=num then
        isLimit = true
   end  
   return isLimit
end


function achievements:sendAchievementsById(id)
    local key=tostring(self.achievementsId[id])
    G_googleSendAchievementKey(key)
end








