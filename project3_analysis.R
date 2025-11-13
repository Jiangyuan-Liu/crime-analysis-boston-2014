# project 3 Crime study # 2014 crime data

# ## Parse the original crime data set
# crime = read.csv('data/crime-incident-reports-july-2012---august-2015-source-legacy-system.csv')
# crime$COMPNOS =NULL
# crime$NatureCode =NULL
# crime$X =NULL
# crime$Y =NULL
# crime$REPORTINGAREA = NULL
# ###Expand the geolocation into lat and lng variables
# crime$Location = as.character(crime$Location)
# tmp = strsplit(gsub(".*\\((.*)\\).*", "\\1", crime$Location), ',')
# tmp = matrix(unlist(tmp), ncol = 2, byrow=T)
# crime$lat = as.numeric(tmp[, 1])
# crime$lng = as.numeric(tmp[, 2])
# crime$DOMESTIC = NULL
# crime$Location = NULL
# library(lubridate)
# crime$DateFormatted = mdy_hms(crime$FROMDATE, tz='EST')
# crime$FROMDATE= NULL
# ### convert to factor
# crime$Year = as.factor(crime$Year)
# crime$Month = as.factor(crime$Month)
# ### Derive the hour of the day the crime takes place
# crime$hr = hour(crime$DateFormatted)
# ### Derive whether the crime took place during the day or at night
# crime$AtNight=(strftime(crime$DateFormatted, format='%H:%M:%S') > "19:00:00")|(strftime(crime$DateFormatted, format='%H:%M:%S') < "07:00:00")
# ### Cut a day into Four chuncks with 6 hour each.
# cutpoints = c(0, 6, 12, 18, 24)
# crime$timeDec = cut(as.numeric(crime$hr), cutpoints)
# ### relevel days of a week
# print(levels(crime$DAY_WEEK))
# crime$DAY_WEEK = factor(crime$DAY_WEEK, levels(crime$DAY_WEEK)[c(4, 2, 6, 7, 5, 1, 3)])
# # UCRPART was found to have upper/lower case confusion
# crime$UCRPART = as.factor(toupper(crime$UCRPART))
# # check the safety at different district
# # replace district code with names
# distrName = c(
# A1 = 'Downtown',
# A15= 'Charlestown',
# A7= 'East Boston',
# B2= 'Roxbury',
# B3= 'Mattapan',
# C6= 'South Boston',
# C11= 'Dorchester',
# D4= 'South End',
# D14= 'Brighton',
# E5= 'West Roxbury',
# E13= 'Jamaica Plain',
# E18= 'Hyde Park',
# HTU= 'Human Traffic Unit'
# )
# crime$ReptDistrName = as.factor(distrName[as.character(crime$REPTDISTRICT)])
# crime$REPTDISTRICT = NULL
# 
# crime <- crime[crime$Year == 2014,] # only extract data from 2014
# crime$Year <- droplevels(crime$Year)
# 
# crime <- crime[crime$ReptDistrName != "Human Traffic Unit",] # remove the useless district name
# crime$ReptDistrName <- droplevels(crime$ReptDistrName)
# rownames(crime) <- NULL
# write.csv(crime,"data/parsed_data/parsed_crime_2014.csv")



#### start analysis
crime <- read.csv("data/parsed_data/parsed_crime_2014.csv", row.names = 1)


# How many days (2013 - 2014)
round(as.numeric(difftime(range(crime$DateFormatted)[2], range(crime$DateFormatted)[1],units = c("days"))))


# cesus tract shape file
library(sp)
library(ggplot2)
library(maptools)
bos.cen <- readShapeSpatial("data/gz_2010_25_140_00_500k/gz_2010_25_140_00_500k.shp")
plot(bos.cen)
library(ggplot2)
bos.cen.fort <- fortify(bos.cen,region='GEO_ID')



# First Plot
# map: crime districts
crime <- read.csv("data/parsed_data/parsed_crime_2014.csv", row.names = 1)

library(sp)
library(ggplot2)
library(maptools)
library(dplyr)
bos_dist <- readShapeSpatial("data/Police_Districts/Police_Districts.shp")
bos_dist.fort <- fortify(bos_dist,region='OBJECTID')
crime %>% group_by(ReptDistrName) %>% summarise(Freq_dist = n()) -> df2
df2 <- df2[complete.cases(df2), ]
df2 <- as.data.frame(df2)
df2$ReptDistrName <- factor(df2$ReptDistrName, levels = df2$ReptDistrName, labels = c("6", "1", "10", "3", "2", "11", "7", "9", "12", "4", "5", "8"))
names(df2)[1] <- "id"
df3 <- merge(bos_dist.fort, df2, by = "id")
pdf("data/plots/crime_incidents_per_district.pdf")
ggplot(df3, aes(long, lat, group = group, fill = Freq_dist)) +
  scale_fill_gradient(limits = range(df3$Freq_dist),
                      low = "purple",
                      high = "yellow") +
  geom_polygon() +
  ggtitle("Boston 12 Police Districts: Frequencies of crime incidents") + coord_fixed(1.2) + theme_void() + guides(fill =
                                                                                                                     guide_legend(title = "The number of crime incidents"))
dev.off()





# Second plot
# Bar chart: average number of crime incidents per day in a week
library(dplyr)
library(ggplot2)

levels(crime$DAY_WEEK) <- c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")


df2 <- crime
df2$DateFormatted <- as.Date(df2$DateFormatted)
weekday_unique <- factor(weekdays(unique(df2$DateFormatted)),levels = c("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"))


df1 <- data.frame(table(crime$DAY_WEEK))
df2 <- data.frame(table(weekday_unique))
df1$Freq <- round(df1$Freq/df2$Freq)

pdf("data/plots/average_per_weekday.pdf")
ggplot(df1, aes(Var1, Freq)) + geom_bar(stat = "identity",fill="steelblue") + ylab("Average number of crime incidents") + xlab("") +geom_text(aes(label=Freq), vjust=-0.3, size=3.5) + theme_minimal()
dev.off()




# Third Plot
# wordcloud: Streets of Crime
# collect streets names, find a display of streets with most crime
street = data.frame(table(crime$STREETNAME))
colnames(street)=c('Name', 'Freq')
street$Name = as.character(street$Name)
# remove street names that are blank
street = street[nchar(street$Name)!=0, ]
# make a word cloud of street with highest crime rate since 2012
library(wordcloud)
pdf("data/plots/street_wordcloud.pdf")
par(mar = c(2,2,2,2))
set.seed(111)
wordcloud(street$Name, street$Freq, min.freq = 200, random.order=F, 
          random.color=T, colors=c('black', 'red', 'steelblue'), scale=c(2,.5))

dev.off()





# Map locations of top 5 streets with the largest number of crime incidents
street = data.frame(table(crime$STREETNAME))
colnames(street)=c('Name', 'Freq')
street$Name = as.character(street$Name)
# remove street names that are blank
street = street[nchar(street$Name)!=0, ]
street <- street[order(street$Freq,decreasing = TRUE),]
top_10_street_df <- crime[crime$STREETNAME %in% street$Name[c(3:7,9,10)],] # selected 7 streets
top_10_street_df$STREETNAME <- droplevels(top_10_street_df$STREETNAME)

library(ggmap)
library(dplyr)
library(celda)
pdf("data/plots/street_map.pdf")
get_map(location = "boston", zoom = 11, maptype = "toner-2011") %>% ggmap() + geom_point(data = top_10_street_df, aes(x = lng, y = lat, color = STREETNAME), size = 1.2) + scale_colour_manual(values=distinct_colors(7)) + theme_void() + theme(legend.key = element_rect(fill = "gray"))
dev.off()

# set.seed(20)
# WASH <- top_10_street_df[top_10_street_df$STREETNAME == "WASHINGTON ST",c(12,13)]
# WashCluster <- kmeans(WASH, 4, nstart = 20)
# table(WashCluster$cluster)
# 
# get_map(location = "boston", zoom = 12, maptype = "roadmap") %>% ggmap() + geom_point(data = WASH, aes(x = lng, y = lat), alpha=0.7, size = 1)
# 




# Hour and 7 streets: density plots
street_df <- crime[crime$STREETNAME %in% street$Name[c(3:7,9,10)],]
street_df$STREETNAME <- droplevels(street_df$STREETNAME)
library(dplyr)
street_df %>% group_by(STREETNAME, hr) %>% summarise(Count_per_day = n()) -> summarised_street_df
summarised_street_df <- as.data.frame(summarised_street_df)
summarised_street_df$STREETNAME <- droplevels(summarised_street_df$STREETNAME)

pdf("data/plots/density_plot.pdf", width = 13)
ggplot(street_df, aes(hr, color = STREETNAME)) + geom_density(size=1) + scale_x_continuous(breaks=seq(0,23,1)) + scale_colour_manual(values=distinct_colors(7)) + theme_dark()
dev.off()




# calculate distances from boston downtown (42.361145, -71.057083)
library(geosphere)
library(measurements)
library(dplyr)
dist_from_downtown <- NULL
for(i in 1:nrow(street_df)){
  dist_from_downtown <- c(dist_from_downtown, conv_unit(distm(c(street_df$lng[i], street_df$lat[i]), c(-71.057083, 42.361145), fun = distHaversine)[1,],"m", "mi"))
}
street_df <- cbind(street_df, dist_from_downtown)

street_df$dist_interval_from_downtown <- cut(street_df$dist_from_downtown, c(0:10))

street_df_no_na <- street_df[complete.cases(street_df), ]
street_df_no_na$STREETNAME <- droplevels(street_df_no_na$STREETNAME)
street_df_no_na %>% group_by(STREETNAME,dist_interval_from_downtown) %>% summarise(n_dist_interval_from_downtown = n()) -> street_dist_count

street_dist_count <- as.data.frame(street_dist_count)

dist_mat <- matrix(0, nrow = 7, ncol = 10)


dist_interval_sum <- NULL

for (i in levels(street_dist_count$STREETNAME)) {
  dist_interval_sum <- c(dist_interval_sum, rep(sum(street_dist_count$n_dist_interval_from_downtown[street_dist_count$STREETNAME == i]), sum(street_dist_count$STREETNAME == i)))
}

street_dist_count <- cbind(street_dist_count, dist_interval_sum)
street_dist_count$percent_dist_interval <- street_dist_count$n_dist_interval_from_downtown/street_dist_count$dist_interval_sum

pdf("data/plots/dist_interval_percentage.pdf", width = 13)
ggplot(street_dist_count, aes(dist_interval_from_downtown, percent_dist_interval, group = STREETNAME, color = STREETNAME)) + geom_line(size=1) + scale_color_manual(values=distinct_colors(7)) +theme_dark()
dev.off()


max_dist_interval <- NULL
for (i in levels(street_dist_count$STREETNAME)) {
  max_dist_interval <- c(max_dist_interval, as.vector(street_dist_count$dist_interval_from_downtown[street_dist_count$STREETNAME == i][which.max(street_dist_count$percent_dist_interval[street_dist_count$STREETNAME == i])]))
}


df11 <- NULL
for (i in 1:7) {
  df11 <- rbind(df11,street_df_no_na[street_df_no_na$STREETNAME == levels(street_dist_count$STREETNAME)[i] & street_df_no_na$dist_interval_from_downtown == max_dist_interval[i],])
  
}

df11$high_crime_rate_interval <- paste(df11$STREETNAME, df11$dist_interval_from_downtown)
pdf("data/plots/high_crime_rate_interval_map.pdf")
get_map(location = "boston", zoom = 11, maptype = "toner-2011") %>% ggmap() + geom_point(data = df11, aes(x = lng, y = lat, color = high_crime_rate_interval), size = 1.2) + scale_colour_manual(values=distinct_colors(7)) + theme_void() + theme(legend.key = element_rect(fill = "gray"),legend.position="bottom")
dev.off()




# Crime type by street

# write.csv(street_df, "data/street_df.csv")
street_df <- read.csv("data/street_df.csv", row.names = 1)
library(dplyr)
street_df %>% group_by(STREETNAME, INCIDENT_TYPE_DESCRIPTION) %>% summarise(Freq = n()) %>% top_n(3,wt=Freq) -> summarized_crime_type_by_street

summarized_crime_type_by_street <- as.data.frame(summarized_crime_type_by_street)
summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION <-as.vector(summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION)
summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION[summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION == "MVAcc"] <- "MOTOR VEHICLE ACCIDENT"
summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION[summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION == "VAL"] <- "VIOLATION OF AUTO LAW"
summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION[summarized_crime_type_by_street$INCIDENT_TYPE_DESCRIPTION == "TOWED"] <- "TOWED MOTOR VEHICLE"

library(ggplot2)
library(celda)
pdf("data/plots/crime_type_by_street.pdf",width = 13)
ggplot(data=summarized_crime_type_by_street, aes(x=STREETNAME, y=Freq, fill=INCIDENT_TYPE_DESCRIPTION)) +
  geom_bar(stat="identity", position=position_dodge()) + scale_fill_manual(values = distinct_colors(6)) + geom_text(aes(label=Freq), vjust=-0.5, color="white",
                                                                                                                                                      position = position_dodge(0.9), size=2.8)+
  theme_dark() + theme(legend.position="bottom")
dev.off()





# Firearms and knife

street_df %>% group_by(STREETNAME,WEAPONTYPE) %>% summarise(Count = n()) -> weapon_df
weapon_df <- as.data.frame(weapon_df)

pdf("data/plots/weapon_type_bar_plot.pdf",width = 10)
ggplot(weapon_df, aes(x=STREETNAME,y=Count, fill = WEAPONTYPE)) + geom_bar(stat="identity",position=position_dodge()) + scale_fill_manual(values=distinct_colors(7)) + geom_text(aes(label=Count), vjust=-0.5, color="white",
                                                                                                                                                                                 position = position_dodge(0.9), size=3.5) + theme_dark() + theme(legend.position="bottom")                                                                                                                                                                                
dev.off()

street_df %>% group_by(STREETNAME, DAY_WEEK) %>% summarise(Count_By_DAY = n()) -> week_df
week_df <- as.data.frame(week_df)
levels(week_df$DAY_WEEK) <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
pdf("data/plots/week_count_plot.pdf",width = 10)
ggplot(week_df, aes(DAY_WEEK,Count_By_DAY,color=STREETNAME,group=STREETNAME)) + geom_line(size=1) + scale_colour_manual(values=distinct_colors(7)) + theme_dark()
dev.off()
